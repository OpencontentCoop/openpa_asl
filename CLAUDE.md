# openpa_asl — guida per Claude

## Scopo

Estensione eZ Publish specializzata per i portali delle **Aziende Sanitarie Locali (ASL)**. È un thin layer (~2K LOC) che estende `openpa_bootstrapitalia` aggiungendo logica di dominio specifica: doppio modello organizzativo (Strutture vs Organizzazioni), validatori custom, editor visuale homepage, blocchi e template specializzati.

---

## Struttura directory

```
classes/
  connectors/
    InfoConnector.php                    ← form contatti homepage
    LockEdit/
      AslLockEditConnector.php           ← entry point lock edit
      AslLockEditConnectorFactory.php    ← factory connector per classe
      AslHomepageLockEditClassConnector.php ← editor visuale homepage (9 sezioni)
  handlers/block/
    tags.php                             ← OpenPABlockHandlerTags
  services/
    content_asl_organization.php         ← ObjectHandlerServiceContentAslOrganization
  validators/
    OrganizationValidator.php            ← struttura vs organizzazione
    EventOrganizationValidator.php       ← organizzatore evento obbligatorio
    BandoRankingValidator.php            ← ranking fields bandi
content/
  openpa_aslhandler.php                  ← handler validazione (extends bootstrapitalia)
autoloads/
  openpaasloperators.php                 ← operator template parse_organization_as_structure_attribute_groups
design/asl/                             ← design theme custom ASL
  override/templates/                   ← override template per classi specifiche
  templates/                            ← pagelayout, zone, atoms, footer
settings/                              ← INI di configurazione
```

---

## Modello organizzativo ASL (concetto chiave)

Le organizzazioni ASL si dividono in due tipi, distinti tramite tag:

- **Strutture**: unità operative (ospedali, presidi, dipartimenti) — nodo sotto `all-structures`
- **Organizzazioni**: enti amministrativi — nodo sotto `management`

La classificazione è **tag-driven**: un'organizzazione è una Struttura se ha tag figli del container con `remote_id = '1227c1bef6b787b8ac584f3806c6a167'`, è una Organizzazione se ha tag dal container `'d2a46e44a1634e5108ed4c9b40fd84a1'`.

`ObjectHandlerServiceContentAslOrganization` implementa questa logica e la espone ai template come `$data['is_structure']`, `$data['structure_types']`, `$data['organization_node']`.

Le Strutture ricevono automaticamente un **doppio nodo**: uno sotto `all-structures` e uno nella gerarchia normale — gestito da `OrganizationValidator::checkStructureAssignment()` al momento del publish.

---

## Validators

Registrati in `settings/openpa.ini.append.php` sotto `[InputValidators]`. Eseguiti prima del publish da `openpa_aslhandler`.

| Validator | Classe | Regola |
|-----------|--------|--------|
| `OrganizationValidator` | `organization` | Se Struttura: obbliga `audience`, `accessibility`, `geo`. Se Organizzazione: obbliga `main_function`. Gestisce doppio nodo. |
| `EventOrganizationValidator` | `event` | Almeno uno tra `organizer` (relazione) o `organizer_text` (testo libero) |
| `BandoRankingValidator` | `bando_concorso` | Almeno uno tra `ranking` (file), `ranking_info` (testo), `ranking_link` (URL) |

Tutti estendono `AbstractBootstrapItaliaInputValidator` da openpa_bootstrapitalia.

---

## Connectors (ocopendata-forms)

### `InfoConnector`
Connector per il form di gestione contatti della homepage ASL.

- Registrato come `info` in `settings/ocopendata_forms.ini.append.php`
- Carica dati da `OpenPAPageData::getContactsData()`
- 3 sezioni: Contatti generali, Social, Integrazioni
- Supporta upload file (logo, favicon, footer_logo, apple_touch_icon, link_header, footer_menu_*)
- Salva tramite `ContentRepository` e `PayloadBuilder`

### `AslHomepageLockEditClassConnector`
Editor visuale per la homepage ASL con 9 sezioni di blocchi ezflow.

| Sezione | Contenuto |
|---------|-----------|
| `home-search` | Ricerca |
| `home-monitoring` | Widget monitoraggio Fascicolo Sanitario (iframe) |
| `home-news` | Novità in evidenza |
| `home-service` | Servizi per categoria (tag-based) |
| `home-fse` | Fascicolo Sanitario Elettronico |
| `home-howto` | Guide "Come fare per" |
| `home-usertype` | Sezione "Tutto per" tipologia utente |
| `home-communications` | Comunicazioni (news + eventi) |
| `home-announcements` | Bandi e concorsi |

Flusso: `getData()` → JSON Schema → `getOptions()` → UI tabbed → `mapSubmitData()` → blocchi ezflow.

---

## Block handler

**`OpenPABlockHandlerTags`** (`classes/handlers/block/tags.php`)

Registrato in `settings/openpa.ini.append.php` sotto `[BlockHandlers]` come `Handlers[Tags/*]`.

Blocco `Tags` configurato in `settings/block.ini.append.php`:
- Parametro `tags`: lista ID o URL slug di tag (comma-separated)
- Parametro `node_id`: root per il tree (default: content root)
- Output: array di `eZTagsObject` → template ne fa `{foreach}` per renderizzare

---

## Template operator

**`parse_organization_as_structure_attribute_groups`**

Organizza gli attributi di un'organizzazione-struttura in gruppi secondo la configurazione classextra di `edit_organization_as_structure`.

```
{def $groups = parse_organization_as_structure_attribute_groups(object=$node, show_all=false())}
{foreach $groups as $group}
  ...
{/foreach}
```

Output: array di gruppi con `slug`, `title`, `attributes`, `wrap`, `evidence` flags. Filtra attributi vuoti (a meno che `show_all=true`).

---

## Design theme `asl`

Registrato in `settings/design.ini.append.php`. Override template per:

| Content type | Override |
|-------------|---------|
| `organization` | Template full, children list, attributo `is_physically_available_at` (mappa) |
| `public_service` | Template `how_to`, `is_physically_available_at` |
| `howto` | Attributo `steps` (object relation list) |
| `bando_concorso` | Attributo `is_open` (boolean custom) |
| `dataset` | Quando sotto `all-structures` |
| `pagina_sito` | Quando sotto `all-structures` |
| `edit_homepage` | Editor visuale via AslHomepageLockEditClassConnector |

---

## Configurazioni INI principali

**`openpa.ini.append.php`:**
```ini
[BlockHandlers]
Handlers[Tags/*]=OpenPABlockHandlerTags

[ObjectHandlerServices]
Services[content_asl_organization]=ObjectHandlerServiceContentAslOrganization

[InputValidators]
InputValidators[]=OrganizationValidator
InputValidators[]=EventOrganizationValidator
InputValidators[]=BandoRankingValidator

[FooterLinks]
Inefficiency=disabled
Helpdesk=enabled
Booking=enabled

[MonitoraggioPS]
ScriptSrc=https://static.opencityitalia.it/widgets/attesa-ps/version/0.4.2/...
```

---

## Dipendenze

- `openpa_bootstrapitalia` — base obbligatoria (handler, validator, lock edit, template operators)
- `openpa` — object handler pattern, page data API
- `ocbootstrap` — UI Bootstrap Italia
- `ocopendata-forms` — base connectors (AbstractBaseConnector)

Non definisce moduli eZ Publish propri: usa quelli di openpa_bootstrapitalia (`prenota_appuntamento`, `accedi`, `area_personale`, ecc.).

---

## File rilevanti

| File | Ruolo |
|------|-------|
| `classes/services/content_asl_organization.php` | Logica strutture vs organizzazioni, tag container lookup |
| `classes/validators/OrganizationValidator.php` | Validazione + gestione doppio nodo strutture |
| `classes/connectors/AslHomepageLockEditClassConnector.php` | Editor visuale homepage (file più grande, 516 linee) |
| `classes/connectors/InfoConnector.php` | Form contatti homepage |
| `classes/connectors/LockEdit/AslLockEditConnectorFactory.php` | Factory connector per remote_id/class |
| `content/openpa_aslhandler.php` | Handler validazione, entry point validators |
| `settings/openpa.ini.append.php` | Registrazione handlers, validators, services |
| `settings/block.ini.append.php` | Configurazione blocchi Tags e SearchByTopicAndUserType |
| `settings/override.ini.append.php` | Regole override template per classi ASL |
