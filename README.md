# Réseau privé 5G autonome sous Open5GS et UERANSIM

Comment vérifier qu’un paquet traverse le cœur 5G quand le téléphone, l’antenne et le serveur tournent sur la même machine virtuelle ? Dans ce laboratoire de Master 2 IRS, chaque terminal dispose de sa propre table de routage. La capture Wireshark permet de suivre le même ping à l’intérieur du tunnel GTP-U, du terminal jusqu’au serveur de test.

Deux terminaux ont joint simultanément le serveur. Chacun a reçu cinq réponses sur cinq. Le cœur a refusé l’enregistrement d’un troisième profil absent de la base des abonnés.

[Déploiement](docs/deploiement.md) · [Analyse des protocoles](docs/protocoles.md) · [Mesures et limites](docs/validation.md)

## Architecture

```mermaid
flowchart TD
  A["Terminal 1 · 10.45.0.2"] --- G["gNB · antenne simulée"]
  B["Terminal 2 · 10.45.0.3"] --- G
  G <-->|N2 · NGAP| M["AMF · accès et mobilité"]
  G <-->|N3 · GTP-U| U["UPF · trafic utilisateur"]
  M <-->|Signalisation| S["SMF · sessions"]
  S <-->|N4 · PFCP| U
  S <-->|Politique de session| P["PCF · politiques"]
  M <-->|Politique d’accès| P
  U <-->|N6 · ogstun| D["Serveur isolé · 192.0.2.1"]
```

Le schéma représente les échanges logiques. Le proxy SCP relaie les appels de services. Le NRF répertorie les fonctions du cœur. L’AUSF et l’UDM interviennent dans l’authentification, tandis que l’UDR accède aux données stockées dans MongoDB.

La VM Ubuntu Server 24.04.5 dispose de quatre processeurs virtuels et de 4 Go de mémoire. UERANSIM simule la liaison radio. Le réseau de données reste local, y compris pour les essais HTTP et DNS.

## Ce que montre la capture

![Requête ICMP encapsulée dans GTP-U](images/19-wireshark-gtpu-user-plane.png)

Dans la trame 4777, les adresses externes identifient le gNB et l’UPF. Le paquet interne conserve la source `10.45.0.2` et la destination `192.0.2.1`. La réponse apparaît dans la trame 4778.

Les [configurations](configs/) reprennent les paramètres du laboratoire. Les [scripts](scripts/) regroupent les commandes exécutées pendant les essais. Leur exécution complète sur une VM neuve reste à valider. Les clés des abonnés et les traces brutes restent hors du dépôt.
