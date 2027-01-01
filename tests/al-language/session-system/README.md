# session-system

Session, Company, User, NavApp, IsolatedStorage, TaskScheduler, StartSession and the system functions.

## Topics

- (area folder itself): 83 AL files that are about the area as a whole or were not given a topic yet.
- `../datatypes/session/startsession/`: what a background session (Session.StartSession) leaves in the database when it fails or ends cleanly (2 AL files).
- `callstack/`: SessionInformation.Callstack read in triggers, procedures and events of every object type (7 AL files, CallstackFullText.al reads the whole text including the frames below the test procedure, CallstackRunnerFrames.al pins every frame of Microsoft's test runner below it).
- `company/`: Company and CompanyName (6 AL files).
- `../datatypes/isolatedstorage/data-type/`, `../datatypes/isolatedstorage/get/`, `../datatypes/codeunit/run/`, `../datatypes/system/deleteencryptionkey/`, `../datatypes/system/encryptionenabled/`, `../datatypes/integer/data-type/`, `../datatypes/system/decrypt/`: IsolatedStorage and encryption (9 AL files).
- `navapp/`: what ModuleInfo answers for the links an app states in its manifest (1 AL file).
- `session/`: Session, User and system functions (11 AL files).
- `transaction-type/`: Database.CurrentTransactionType across a Commit, a test method, a rollback and an Update report, in the states beside the cells of the area folder (1 AL file).
- `sessionsettings-row/`: what SessionSettings.Init answers when the User Personalization row changes, in the test session and in a started session (3 AL files).
- `startsession-open-error/`: what the StartSession statement raises when the company open of the new session fails (2 AL files).
- `system-application/`: System Application codeunits used from tests (2 AL files).

A new topic gets a line here in the same pull request (standing rule 8 in CONTRIBUTING.md).

## Shared fixtures used here

- codeunit 69160 "Probe Observer": 59 files
- table 60000 "ALT Universal": 7 files
- table 60003 "ALT Trigger Log": 2 files
- table 60291 "ALT CRM Entity": 2 files
- table 60002 "ALT Triggered": 1 file
- table 60004 "ALT Parent": 1 file
- table 60005 "ALT Child": 1 file
- table 60001 "ALT Composite": 1 file
- codeunit 67581 "ALT IS Store Subscriber": 1 file
- enum 60009 "ALT Status": 1 file
- table 60008 "ALT Blob": 1 file

## Other apps

- Same area in other apps (only what cannot compile in the Cloud app): none.
- Must-not-compile cases (12, in `tests/must-not-compile/cases/`, listed by `tests/must-not-compile/areas.tsv`): `0560-navapp-getcallstackmoduleinfos`, `0565-session-aitokensused-is-onprem`, `0567-database-changeuserpassword-is-onprem`, `0568-database-setuserpassword-is-onprem`, `0569-database-exportdata-is-onprem`, `0570-database-importdata-is-onprem`, `0575-session-logsecurityaudit-is-onprem`, `0963-isolatedstorage-get-isolationlevel`, `0965-navapp-resources-appid`, `2791-loadpackagedata-no-argument`, `2792-loadpackagedata-two-arguments`, `2793-loadpackagedata-used-as-value`.

## Adding a test

1. Search this area for a test that already pins the behavior. If one does, cite it and write nothing.
2. Add `[Test]` procedures at the end of the existing codeunit of the topic. Make a new codeunit only for a new topic.
3. Use the shared fixtures. A local object needs a `// local object: <reason>` line.
4. Name the folder after the topic, never after a writer, an issue or a batch.
5. Renaming a test or a codeunit, or renumbering a codeunit, needs a line in `tests/rename-map.tsv`. Read the standing rules in `CONTRIBUTING.md` first.
