# Guida alla release v3.0.0

La [release v3.0.0](https://github.com/joxDev12/ricercaCasa/releases/tag/v3.0.0) è la distribuzione pubblica con immagini pronte. Per i comandi di installazione, parti dal [README](../../README.md#installazione). Lo script richiede una shell con `sh` e `curl`, Docker avviato, Compose v2 e una tra le utilità `sha256sum` e `shasum`. Su Windows serve un ambiente compatibile con la shell e con Docker.

## Cosa succede all'avvio

1. Lo script prepara `~/.ricercacasa`, scarica gli asset e confronta i checksum SHA-256 prima di avviare Docker.
2. Genera i secret locali (password PostgreSQL, chiave applicativa e token di configurazione) se non esistono. I file dei secret e `release.env` vengono impostati con permessi `600`.
3. Il bootstrap avvia solo l'updater all'indirizzo predefinito [127.0.0.1:8081](http://127.0.0.1:8081). Dal wizard si avviano PostgreSQL, le migrazioni una tantum, il backend e il frontend.
4. Dopo le verifiche di avvio, apri l'applicazione su [127.0.0.1:8080](http://127.0.0.1:8080).

Se lo script segnala un comando mancante, verifica `curl` e `docker compose version` nella stessa shell. Se segnala checksum errati, non procedere: riscarica gli asset dalla release e verifica che non provengano da versioni diverse. Se l'app non si apre su 8080, verifica prima lo stato nel wizard sulla porta 8081.

Il backend non monta il socket Docker. L'updater usa il socket per orchestrare i container: trattalo come un componente con privilegi elevati e non esporre la dashboard su Internet.

## Asset pubblicati

| File | Scopo |
| --- | --- |
| `install.sh` | Installa il bootstrap pubblico |
| `bootstrap-compose.yaml` | Avvia l'updater |
| `compose.yaml` | Definisce lo stack con immagini già compilate, senza `build:` |
| `release.env.example` | Modello della configurazione locale |
| `manifest.json`, `manifest.schema.json` | Descrivono la release e i riferimenti alle immagini per digest |
| `checksums.txt` | Elenco dei checksum SHA-256 degli asset |

La versione dell'updater è separata da quella del frontend e del backend. Per l'avvio dal sorgente usa il percorso [Sviluppo locale](../../README.md#sviluppo-locale): quello script compila le immagini dal checkout e non è l'installer pubblico. Per il disegno dei futuri aggiornamenti consulta il [piano dell'updater](v3.2-updater-release-plan.md).
