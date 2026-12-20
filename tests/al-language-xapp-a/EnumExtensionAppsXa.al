// The enums of tests/al-language/table-objects/extensions/EnumExtensionAppsOrder.al and the enum extensions of this app: cross-app
// fixtures B and D extend them too (al-runner issue 10897). No code uses them.

enum 93966 "FIX XA Order B Low" { Extensible = true; value(0; Zero) { } }
enum 93967 "FIX XA Order B High" { Extensible = true; value(0; Zero) { } }
enum 93968 "FIX XA Order Two In A" { Extensible = true; value(0; Zero) { } }
enum 93969 "FIX XA Order Two In B" { Extensible = true; value(0; Zero) { } }
enum 93974 "FIX XA Order B And D" { Extensible = true; value(0; Zero) { } }
enum 93975 "FIX XA Order Only B" { Extensible = true; value(0; Zero) { } }
// Corpus pull request 2369, review round 1, MED 1: the app that comes first adds the higher ordinal, or the id order and the ordinal
// order of the extensions of one app disagree.
enum 93970 "FIX XA Order B Low Rev" { Extensible = true; value(0; Zero) { } }
enum 93971 "FIX XA Order B High Rev" { Extensible = true; value(0; Zero) { } }
enum 93972 "FIX XA Order B And D Rev" { Extensible = true; value(0; Zero) { } }
enum 93973 "FIX XA Order Id Ord In A" { Extensible = true; value(0; Zero) { } }
enum 93976 "FIX XA Order Id Ord In B" { Extensible = true; value(0; Zero) { } }

enumextension 93979 "FIX XA Order B Low A" extends "FIX XA Order B Low" { value(1; A1) { } }

enumextension 93970 "FIX XA Order B High A" extends "FIX XA Order B High" { value(1; A1) { } }

// The higher id first.
enumextension 93978 "FIX XA Order Two In A Late" extends "FIX XA Order Two In A" { value(2; A2) { } }
enumextension 93977 "FIX XA Order Two In A Early" extends "FIX XA Order Two In A" { value(1; A1) { } }

enumextension 93976 "FIX XA Order Two In B A" extends "FIX XA Order Two In B" { value(1; A1) { } }

// The ordinal 2 here, the ordinal 1 in fixture B: the id of B (54127) is lower.
enumextension 93975 "FIX XA Order B Low Rev A" extends "FIX XA Order B Low Rev" { value(2; A2) { } }

// The ordinal 2 here, the ordinal 1 in fixture B: the id of B (93987) is higher.
enumextension 93974 "FIX XA Order B High Rev A" extends "FIX XA Order B High Rev" { value(2; A2) { } }

// Three extensions: by id 93960 (2), 93961 (3), 93962 (1); in the file 93961, 93962, 93960. Id order, file order and ordinal order
// all differ.
enumextension 93961 "FIX XA Order Id Ord In A Mid" extends "FIX XA Order Id Ord In A" { value(3; A3) { } }
enumextension 93962 "FIX XA Order Id Ord In A High" extends "FIX XA Order Id Ord In A" { value(1; A1) { } }
enumextension 93960 "FIX XA Order Id Ord In A Low" extends "FIX XA Order Id Ord In A" { value(2; A2) { } }
