// Cross-app fixture B of tests/al-language/table-objects/extensions/EnumExtensionAppsOrder.al: enum extensions of the enums of fixture A
// (al-runner issue 10897). Where two extend one enum, the higher id comes first. No code uses them.

enumextension 54120 "FIX XB Order B Low B" extends "FIX XA Order B Low" { value(2; B2) { } }

enumextension 93986 "FIX XB Order B High B" extends "FIX XA Order B High" { value(2; B2) { } }

enumextension 54121 "FIX XB Order Two In A B" extends "FIX XA Order Two In A" { value(3; B3) { } }

enumextension 54123 "FIX XB Order Two In B Late" extends "FIX XA Order Two In B" { value(3; B3) { } }
enumextension 54122 "FIX XB Order Two In B Early" extends "FIX XA Order Two In B" { value(2; B2) { } }

enumextension 54124 "FIX XB Order B And D B" extends "FIX XA Order B And D" { value(1; B1) { } }

enumextension 54126 "FIX XB Order Only B Late" extends "FIX XA Order Only B" { value(2; B2) { } }
enumextension 54125 "FIX XB Order Only B Early" extends "FIX XA Order Only B" { value(1; B1) { } }
