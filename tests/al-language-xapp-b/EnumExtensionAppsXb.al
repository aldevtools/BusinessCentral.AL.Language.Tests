// Cross-app fixture B of tests/al-language/table-objects/extensions/EnumExtensionAppsOrder.al: enum extensions of the enums of fixture A
// (al-runner issue 10897). Where two extend one enum, the higher id comes first; for the three of "FIX XA Order Id Ord In B" the comment
// above them gives the order. No code uses them.

enumextension 54120 "FIX XB Order B Low B" extends "FIX XA Order B Low" { value(2; B2) { } }

enumextension 93986 "FIX XB Order B High B" extends "FIX XA Order B High" { value(2; B2) { } }

enumextension 54121 "FIX XB Order Two In A B" extends "FIX XA Order Two In A" { value(3; B3) { } }

enumextension 54123 "FIX XB Order Two In B Late" extends "FIX XA Order Two In B" { value(3; B3) { } }
enumextension 54122 "FIX XB Order Two In B Early" extends "FIX XA Order Two In B" { value(2; B2) { } }

enumextension 54124 "FIX XB Order B And D B" extends "FIX XA Order B And D" { value(1; B1) { } }

enumextension 54126 "FIX XB Order Only B Late" extends "FIX XA Order Only B" { value(2; B2) { } }
enumextension 54125 "FIX XB Order Only B Early" extends "FIX XA Order Only B" { value(1; B1) { } }

// Corpus pull request 2369, review round 1, MED 1: the ordinal 1 here, the ordinal 2 in fixture A (or D), which this app is predicted to
// come after (or before).
enumextension 54127 "FIX XB Order B Low Rev B" extends "FIX XA Order B Low Rev" { value(1; B1) { } }

enumextension 93987 "FIX XB Order B High Rev B" extends "FIX XA Order B High Rev" { value(1; B1) { } }

enumextension 54128 "FIX XB Order B And D Rev B" extends "FIX XA Order B And D Rev" { value(2; B2) { } }

// Three extensions: by id 54129 (2), 54130 (3), 54131 (1); in the file 54130, 54131, 54129. Id order, file order and ordinal order
// all differ.
enumextension 54130 "FIX XB Order Id Ord In B Mid" extends "FIX XA Order Id Ord In B" { value(3; B3) { } }
enumextension 54131 "FIX XB Order Id Ord In B High" extends "FIX XA Order Id Ord In B" { value(1; B1) { } }
enumextension 54129 "FIX XB Order Id Ord In B Low" extends "FIX XA Order Id Ord In B" { value(2; B2) { } }
