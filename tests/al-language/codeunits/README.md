# codeunits

Codeunit.Run, OnRun, SingleInstance, TableNo, interfaces, procedures and overloads, call depth.

## Topics

- (area folder itself): 102 AL files that are about the area as a whole or were not given a topic yet.
- `call-depth/`: call depth (3 AL files).
- `code-coverage/`: code coverage (3 AL files).
- `interfaces/`: interfaces (18 AL files).
- `../language/methods/general/`, `../objects/general/`: procedures, overloads, var parameters (5 AL files).
- `run-onrun/`: Codeunit.Run, OnRun and commit behavior, and what a NumberSequence restart or delete keeps through a rollback (21 AL files).

A new topic gets a line here in the same pull request (standing rule 8 in CONTRIBUTING.md).

## Shared fixtures used here

- codeunit 69160 "Probe Observer": 34 files
- table 60000 "ALT Universal": 14 files
- codeunit 60014 "ALT Event Publisher": 6 files
- table 60003 "ALT Trigger Log": 5 files
- codeunit 60033 "ALT Manual Event Sub": 3 files
- codeunit 60015 "ALT Event Subscriber": 2 files
- page 60414 "ALT Run Tx None Card": 2 files
- codeunit 60967 "ALT IncludeSender Cu Pub": 1 file
- codeunit 60970 "ALT Sender Position Pub": 1 file
- table 60966 "ALT IncludeSender Table Pub": 1 file
- codeunit 60049 "ALTImplicitReturnCallee": 1 file
- codeunit 60036 "ALTImplicitReturnProbe": 1 file

## Other apps

- Same area in other apps (only what cannot compile in the Cloud app): none.
- Must-not-compile cases (82, in `tests/must-not-compile/cases/`, listed by `tests/must-not-compile/areas.tsv`): `0036-two-codeunits-same-id`, `0050-interface-not-implemented`, `0059-rec-in-codeunit-without-tableno`, `0213-unknown-codeunit-var`, `0215-implements-unknown-interface`, `0223-codeunit-run-unknown-id`, `0309-tableno-on-page`, `0310-datapercompany-on-codeunit`, `0312-unknown-property-codeunit`, `0322-interface-wrong-return-type`, `0323-interface-wrong-parameter`, `0324-interface-assign-unrelated`, `0325-interface-with-body`, `0353-xrec-in-codeunit`, `0356-call-local-procedure-other-codeunit`, `0357-protected-var-other-codeunit`, `0358-global-var-via-codeunit-variable`, `0360-protected-procedure-other-codeunit`, `0576-codeunit-run-by-name-runtime17`, `0705-interface-scope-onprem`, `0706-testisolation-on-test-codeunit`, `0780-codeunit-requiredtestisolation-without-test-subtype`, `0781-codeunit-testtype-without-test-subtype`, `0782-codeunit-testtype-invalid-value`, `0783-codeunit-requiredtestisolation-invalid-value`, `1242-codeunit-var-and-value-parameter-same-name`, `1377-interface-implementation-local-and-onprem`, `1388-as-cast-to-non-interface`, `1443-codeunit-protected-var-datascope`, `1445-internal-interface-keyword`, `1570-requiredpending-on-interface-method`, `1571-requiredpending-on-interface-method-before-29`, `1572-requiredpending-on-interface-method-bc27`, `1768-interface-impl-drops-temporary`, `1769-interface-from-unrelated-enum`, `1776-interface-declares-trigger`, `1777-defaultimplementation-same-interface-twice`, `1778-value-implementation-same-interface-twice`, `1779-scope-attribute-on-interface-member`, `1780-inherited-default-method-on-codeunit-variable`, `1781-onprem-override-of-default-method`, `2115-test-codeunit-name-31-characters`, `2120-codeunit-name-31-characters`, `2121-codeunit-name-36-characters`, `2147-three-codeunits-same-id`, `2148-codeunit-id-of-dependency-app`, `2166-exit-value-in-interface-implementation`, `2167-too-few-arguments-codeunit-variable`, `2262-enum-type-before-field-tableno-only-field-enum`, `2267-enum-type-before-field-tableno-onrun`, `2291-ternary-codeunit-true-interface-false`, `2712-compare-two-codeunit-variables-named-this`, `3140-tableno-procedure-bare-field`, `3141-tableno-procedure-rec`, `3142-tableno-procedure-xrec`, `3143-tableno-procedure-bare-record-method`, `3144-tableno-procedure-bare-modify`, `3145-tableno-procedure-rec-method`, `3146-tableno-local-procedure-bare-field`, `3147-tableno-local-procedure-rec`, `3148-tableno-internal-procedure-bare-field`, `3149-tableno-event-subscriber-bare-field`, `3150-tableno-event-subscriber-rec`, `3151-tableno-test-procedure-bare-field`, `3152-tableno-procedure-param-rec-and-bare-field`, `3153-tableno-onrun-xrec`, `3154-tableno-procedure-version-type-member`, `3156-tableno-procedure-text-field-contains`, `3157-tableno-procedure-strlen-text-field`, `3163-codeunit-unknown-quoted-field-name`, `4361-codeunit-property-after-procedure`, `4362-codeunit-property-after-trigger`, `4363-codeunit-property-after-attributed-procedure`, `4366-interface-property-after-procedure`, `4412-codeunit-property-after-var`, `4624-codeunit-every-value-property-after-var`, `4640-codeunit-property-after-var-and-procedure`, `4641-codeunit-foreign-property-after-var-or-procedure`, `4653-codeunit-each-member-around-var-then-property`, `4658-option-value-alc-does-not-read-per-kind`, `4916-option-value-before-members-per-kind`, `5514-codeunit-without-id`.

## Adding a test

1. Search this area for a test that already pins the behavior. If one does, cite it and write nothing.
2. Add `[Test]` procedures at the end of the existing codeunit of the topic. Make a new codeunit only for a new topic.
3. Use the shared fixtures. A local object needs a `// local object: <reason>` line.
4. Name the folder after the topic, never after a writer, an issue or a batch.
5. Renaming a test or a codeunit, or renumbering a codeunit, needs a line in `tests/rename-map.tsv`. Read the standing rules in `CONTRIBUTING.md` first.
