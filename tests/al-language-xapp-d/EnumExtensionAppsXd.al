// Cross-app fixture D of tests/al-language/table-objects/extensions/EnumExtensionAppsOrder.al: an enum extension of an enum of fixture A,
// which fixture B extends too; B and D do not depend on each other (al-runner issue 10897). No code uses it.

enumextension 54160 "FIX XD Order B And D D" extends "FIX XA Order B And D" { value(2; D2) { } }
