# Reproduire le laboratoire

Utiliser une VM Ubuntu Server 24.04 LTS x86-64 dédiée, avec AVX, 4 Go de mémoire, quatre processeurs virtuels et 40 Go de disque. Prendre un instantané avant les essais. L’interface NAT sert à l’installation et à l’administration. Les services de test restent dans le réseau virtuel. Exécuter les commandes depuis la racine du dépôt.

## Préparer le cœur

Installer [MongoDB 8.0](https://www.mongodb.com/docs/v8.0/tutorial/install-mongodb-on-ubuntu/) depuis le dépôt officiel pour Ubuntu Noble. Le laboratoire utilisait MongoDB 8.0.40 et [Open5GS](https://open5gs.org/open5gs/docs/guide/01-quickstart/) 2.8.0~noble5. Le dépôt latest peut évoluer.

```bash
sudo systemctl enable --now mongod
mongosh --quiet open5gs --eval 'db.adminCommand({ping:1})'
sudo apt update
sudo apt install -y build-essential cmake git curl openssl gettext-base software-properties-common libsctp-dev lksctp-tools iproute2 iptables tcpdump iperf3 dnsutils dnsmasq-base python3
sudo modprobe sctp
sudo modprobe tun
sudo add-apt-repository -y ppa:open5gs/latest
sudo apt update && sudo apt install -y open5gs
systemctl list-units 'open5gs-*' --no-pager
ip -br addr show ogstun
```

Comparer les fichiers de /etc/open5gs avec les extraits de configs/open5gs. Le laboratoire conserve les valeurs par défaut de cette version. Vérifier le réseau 999/70, la zone TAC 1, la tranche SST 1 et la passerelle 10.45.0.1/16. Le gNB contacte l’AMF sur 127.0.0.5 et l’UPF sur 127.0.0.7.

## Compiler et créer les profils

Sur une base de laboratoire vide, exécuter une seule fois les commandes suivantes. Le modèle UE reprend les paramètres utiles de la simulation. Les clés aléatoires restent dans ~/.5g-secrets. Réserver la VM à un seul utilisateur car l’outil de gestion reçoit les clés en arguments.

```bash
mkdir -p ~/5g-lab/tools
git clone --branch v3.3.0 --depth 1 https://github.com/aligungr/UERANSIM.git ~/5g-lab/UERANSIM
make -C ~/5g-lab/UERANSIM -j2
curl -fSL https://raw.githubusercontent.com/open5gs/open5gs/v2.8.0/misc/db/open5gs-dbctl -o ~/5g-lab/tools/open5gs-dbctl
chmod 700 ~/5g-lab/tools/open5gs-dbctl
bash scripts/abonne.sh 1
bash scripts/abonne.sh 99
bash scripts/abonne.sh 2
```

## Démarrer les services

Ouvrir trois terminaux. Lancer une commande par terminal dans l’ordre indiqué. Attendre la réussite de NG Setup avant de lancer le premier terminal mobile. Conserver la capture dans un dossier privé et arrêter tcpdump avant le test de débit.

```bash
sudo tcpdump -Z "$USER" -i lo -nn -U -w "$HOME/.5g-secrets/session.pcap" 'sctp or udp port 2152 or udp port 8805 or tcp port 7777'
~/5g-lab/UERANSIM/build/nr-gnb -c configs/ueransim/gnb.yaml
sudo ~/5g-lab/UERANSIM/build/nr-ue -c ~/.5g-secrets/ue1.yaml
```

Dans un quatrième terminal, vérifier que la chaîne FORWARD ne contient aucune règle sur cette VM neuve. Le script réseau ajoute des règles temporaires et active le routage sur ogstun et veth-core. Vérifier les adresses attribuées avant chaque déplacement. Si elles diffèrent de 10.45.0.2 et 10.45.0.3, adapter les scripts et les règles.

```bash
sudo iptables -S FORWARD
sudo bash scripts/isoler.sh 1
sudo bash scripts/reseau.sh
sudo ip netns exec ue ping -c 5 192.0.2.1
mkdir -p ~/5g-lab/web
echo 'Test HTTP du laboratoire 5G' > ~/5g-lab/web/index.html
sudo -v
sudo ip netns exec dn python3 -m http.server 8080 --bind 192.0.2.1 --directory "$HOME/5g-lab/web" &
sudo ip netns exec ue curl -i http://192.0.2.1:8080
sudo ip netns exec dn dnsmasq --conf-file=/dev/null --no-resolv --no-hosts --bind-interfaces --listen-address=192.0.2.1 --host-record=web.5g.test,192.0.2.1 --pid-file=/run/5g-dnsmasq.pid
sudo ip netns exec ue dig @192.0.2.1 web.5g.test A
```

Après avoir arrêté tcpdump, mesurer le débit puis vérifier que le profil 99 reçoit un refus explicite. L’expiration du délai seule ne prouve pas le rejet.

```bash
sudo ip netns exec dn iperf3 -s -B 192.0.2.1 -D
sudo ip netns exec ue iperf3 -c 192.0.2.1 -t 10
sudo ip netns exec ue iperf3 -c 192.0.2.1 -t 10 -R
sudo timeout 15 ~/5g-lab/UERANSIM/build/nr-ue -c ~/.5g-secrets/ue99.yaml
```

Lancer le deuxième terminal mobile dans une cinquième console.

```bash
sudo ~/5g-lab/UERANSIM/build/nr-ue -c ~/.5g-secrets/ue2.yaml
```

Après attribution de l’adresse, revenir dans la quatrième console.

```bash
sudo bash scripts/isoler.sh 2
sudo bash scripts/test-duo.sh
```

En fin de séance, arrêter les terminaux simulés et le gNB avec Ctrl+C. Redémarrer la VM pour retirer les espaces réseau et les règles temporaires. Les abonnés restent dans MongoDB. Pour rejouer les essais, reprendre au démarrage des services avec un nouveau nom de capture.
