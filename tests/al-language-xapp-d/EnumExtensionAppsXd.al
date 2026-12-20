// Cross-app fixture D of tests/al-language/table-objects/extensions/EnumExtensionAppsOrder.al: enum extensions of two enums of fixture A,
// which fixture B extends too; B and D do not depend on each other (al-runner issue 10897). No code uses them.

enumextension 54160 "FIX XD Order B And D D" extends "FIX XA Order B And D" { value(2; D2) { } }

// Corpus pull request 2369, review round 1, MED 1: the ordinal 1 here, the ordinal 2 in fixture B.
enumextension 54161 "FIX XD Order B And D Rev D" extends "FIX XA Order B And D Rev" { value(1; D1) { } }
