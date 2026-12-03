# RicercaCasa

RicercaCasa è un'app web personale per cercare casa su più portali e organizzare gli annunci in un unico posto. Si installa con Docker sul proprio computer: preferiti, note e appuntamenti restano nel database locale.

[Installa la release v3.0.0](#installazione) · [Guarda i mockup](#anteprima) · [Esplora il codice](#struttura-del-progetto)

## Cosa puoi fare

- Cercare da un'unica interfaccia tramite le integrazioni per Immobiliare.it, Idealista e Casa.it. La disponibilità degli annunci dipende dai singoli portali.
- Confrontare annunci e raggruppare le inserzioni dello stesso immobile mantenendo i riferimenti alle fonti originali.
- Salvare immobili, aggiungere note e appuntamenti e tenere traccia di cosa hai già contattato o visitato.

## Installazione

La [release v3.0.0](https://github.com/joxDev12/ricercaCasa/releases/tag/v3.0.0) è la prima versione pubblica installabile con la procedura guidata. Non serve installare Node.js o PostgreSQL sul computer.

1. Avvia Docker Engine o Docker Desktop e verifica di avere Docker Compose v2 (`docker compose version`).
2. In una shell con `curl` e `sh`, scarica lo script pubblicato:

   ```sh
   curl -fL https://github.com/joxDev12/ricercaCasa/releases/download/v3.0.0/install.sh -o install-ricercacasa.sh
   ```

3. Solo se il download è riuscito, leggi lo script se vuoi, poi esegui `sh install-ricercacasa.sh`.
4. Apri l'[updater](http://127.0.0.1:8081) e segui la procedura guidata. Al termine, apri [RicercaCasa](http://127.0.0.1:8080).

Lo script verifica gli asset della release e prepara `~/.ricercacasa`. L'updater avvia il database e l'applicazione e controlla che siano pronte. Solo il container updater ha accesso al socket Docker, che dà privilegi elevati sull'host. La distribuzione è pensata per l'uso personale in locale, non per l'esposizione su Internet. Vedi la [guida alla release v3.0.0](docs/V3/v3-guida-release.md) per prerequisiti, asset e controlli di avvio.

## Anteprima

I file qui sotto sono mockup di progetto, non screenshot della release.

![Mockup della home di RicercaCasa](docs/Mockups/v1/Home_v1.png)

[Apri il mockup della pagina di dettaglio](docs/Mockups/v2/Dettaglio_v1.svg).

## Struttura del progetto

| Cartella | Contenuto |
| --- | --- |
| [ricercaCasa/](ricercaCasa/) | Interfaccia React 19, TypeScript, Vite e Tailwind CSS |
| [backend/](backend/) | API Node.js ed Express, normalizzazione, deduplicazione e migrazioni PostgreSQL |
| [updater/](updater/) | Procedura guidata, installazione e verifiche di avvio |
| [deployment/](deployment/) | Docker Compose, script di installazione, manifest e smoke test |
| [docs/](docs/) | Analisi, mockup e documentazione tecnica |

L'interfaccia comunica con il backend Express, che salva i dati in PostgreSQL 17. La release distribuisce immagini precompilate tramite GitHub Container Registry e usa il manifest per referenziarle con digest SHA-256. Per i dettagli, vedi l'[architettura dell'updater](docs/V3/v3-architettura-wizard-updater-docker.md).

## Sviluppo locale

Per lavorare sul codice, clona il repository. Usa Node.js 22, la versione adottata dalla [CI](.github/workflows/ci.yml).

```sh
git clone https://github.com/joxDev12/ricercaCasa.git
cd ricercaCasa

(cd backend && npm ci && npm test)
(cd ricercaCasa && npm ci && npm run lint && npm run build)
node --test updater/tests/*.test.js
```

Su Linux, con Docker e Compose v2 attivi, puoi anche compilare e avviare lo stack dal checkout con `bash deployment/install.sh` (non è il percorso di installazione della release). La CI verifica le migrazioni PostgreSQL e l'avvio con Docker. I test dei provider usano dati di prova: non verificano che i portali rispondano in tempo reale.

## Stato e limiti

- **Disponibile in v3.0.0:** ricerca, salvataggi, note, appuntamenti e prima installazione guidata.
- **Non ancora incluso in v3.0.0:** aggiornamenti automatici tra versioni, backup automatici, rollback e monitoraggio della compatibilità dei portali.
- **Fonti esterne:** RicercaCasa non è affiliato ai portali indicati. Un cambiamento sul sito di un portale può rendere alcuni risultati indisponibili. Usa RicercaCasa nel rispetto dei termini di servizio e delle regole applicabili.

Per approfondire, vedi l'[analisi funzionale](docs/AF/v3-analisi-funzionale.md) e il [piano dell'updater](docs/V3/v3.2-updater-release-plan.md).
