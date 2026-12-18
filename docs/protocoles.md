# Lecture de la trace Wireshark

Les numéros de trame correspondent à la capture locale du 18 décembre 2026. Pour une nouvelle capture, rechercher les messages par protocole. Les numéros et les identifiants de tunnel peuvent changer.

| Trames | Observation | Interprétation |
|---|---|---|
| 347 à 353 | INIT, INIT_ACK, COOKIE_ECHO et COOKIE_ACK, puis NGSetupRequest et NGSetupResponse | Le gNB ouvre une association SCTP avec l’AMF sur le port 38412 et termine la procédure NG Setup. |
| 1652, 1718 et 1719 | Registration Request, Authentication Request et Synch failure, cause 21 | Le terminal signale un décalage du compteur de séquence. |
| 1740, 1741 et 1762 | Nouvelle demande, réponse du terminal et Security Mode Command | La procédure reprend après la resynchronisation. |
| 1837 et 1849 | POST vers /npcf-am-policy-control/v1/policies puis HTTP 201 | La PCF crée une association de politique d’accès. |
| 1907, 1939 et 1940 | POST vers /npcf-smpolicycontrol/v1/sm-policies, HTTP 201 puis données JSON | La PCF renvoie la politique de session. |
| 1945 et 1946 | Demande et acceptation de la session PFCP | Le SMF transmet à l’UPF les règles de détection et de traitement des paquets. |
| 1956, 1963 et 1969 | Acceptation de session PDU visible dans l’échange de services puis requête et réponse NGAP | Le cœur et le gNB établissent les ressources nécessaires au trafic. |
| 1972 et 1973 | Modification PFCP acceptée | Le SMF met à jour la session de l’UPF. |
| 4777 à 4806 | Cinq paires de requêtes et réponses ICMP dans GTP-U | Les identifiants de tunnel valent 0x00001daa en montée et 0x00000001 en descente. |

## Limites du décodage

Le journal du terminal indique une protection d’intégrité NIA2 et un chiffrement nul NEA0. Il confirme Registration Accept et Registration Complete. La vue Wireshark utilisée affiche uniquement le transport NAS pour plusieurs trames, dont la 1763. Ce libellé seul ne permet pas de conclure que le contenu est chiffré.

## Décision de la PCF

![Politique de session renvoyée par la PCF](../images/21-wireshark-pcf-qos-policy.png)

La trame 1940 indique un débit agrégé autorisé de 1 Gbit/s dans chaque sens, un indice de qualité de service 5QI de 9 et une priorité d’allocation et de rétention de 8. Cette réponse documente la décision de la PCF. Pour vérifier le plafonnement effectif, il faudrait modifier la limite et répéter les mesures.

## Filtres utiles

```text
sctp || ngap
pfcp.msg_type >= 50 && pfcp.msg_type <= 53
gtp && icmp && ip.addr == 192.0.2.1
http2 && ip.addr == 127.0.0.13
```
