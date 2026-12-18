# Résultats des essais

| Essai | Résultat observé |
|---|---|
| [Connexion du gNB](../images/05-gnb-ng-setup.png) | L’AMF accepte la procédure NG Setup. |
| [Ping du premier terminal](../images/10-5g-end-to-end-connectivity.png) | 5 réponses sur 5, aller-retour moyen de 1,923 ms. |
| [HTTP](../images/11-5g-http-connectivity.png) | Le serveur reçoit une requête de 10.45.0.2 et répond avec le code 200. |
| [DNS](../images/12-5g-dns-resolution.png) | Le serveur interrogé explicitement renvoie 192.0.2.1 pour web.5g.test. |
| [Profil inconnu](../images/22-unregistered-subscriber-rejection.png) | La connexion radio simulée aboutit, puis le cœur refuse l’enregistrement avec FIVEG_SERVICES_NOT_ALLOWED. |
| [Deux terminaux en parallèle](../images/25-simultaneous-multi-ue-connectivity.png) | Chaque terminal reçoit 5 réponses sur 5. Les moyennes atteignent 1,015 ms et 0,924 ms. |

## Débit TCP

![Mesures iperf3 dans les deux sens](../images/13-5g-throughput-iperf3.png)

Sur deux essais successifs de dix secondes, iperf3 mesure 1,04 Gbit/s dans chaque sens. L’émetteur comptabilise 1 031 retransmissions en montée et 1 838 en descente. Leur cause reste à déterminer. Ces mesures portent sur une seule VM, sans propagation radio réelle. Les séries de cinq pings sont trop courtes pour estimer la fiabilité du réseau à long terme.
