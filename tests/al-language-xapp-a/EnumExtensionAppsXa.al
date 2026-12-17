// The enums of tests/al-language/table-objects/extensions/EnumExtensionAppsOrder.al and the enum extensions of this app: cross-app
// fixtures B and D extend them too (al-runner issue 10897). No code uses them.

enum 93966 "FIX XA Order B Low" { Extensible = true; value(0; Zero) { } }
enum 93967 "FIX XA Order B High" { Extensible = true; value(0; Zero) { } }
enum 93968 "FIX XA Order Two In A" { Extensible = true; value(0; Zero) { } }
enum 93969 "FIX XA Order Two In B" { Extensible = true; value(0; Zero) { } }
enum 93974 "FIX XA Order B And D" { Extensible = true; value(0; Zero) { } }
enum 93975 "FIX XA Order Only B" { Extensible = true; value(0; Zero) { } }

enumextension 93979 "FIX XA Order B Low A" extends "FIX XA Order B Low" { value(1; A1) { } }

enumextension 93970 "FIX XA Order B High A" extends "FIX XA Order B High" { value(1; A1) { } }

// The higher id first.
enumextension 93978 "FIX XA Order Two In A Late" extends "FIX XA Order Two In A" { value(2; A2) { } }
enumextension 93977 "FIX XA Order Two In A Early" extends "FIX XA Order Two In A" { value(1; A1) { } }

enumextension 93976 "FIX XA Order Two In B A" extends "FIX XA Order Two In B" { value(1; A1) { } }
