// First by path: the extensions with the Removed keys of the GF tables, the live extensions of the LF tables.
// The object ids run the other way round, so object order and path order differ. Codeunit 76440 "LT CKR Next Key Row".
tableextension 76450 "LT CKR One GF Gone" extends "LT CKR One GF"
{
    fields { field(76452; C; Integer) { } }
    keys { key(C; C) { ObsoleteState = Removed; ObsoleteReason = 'removed'; ObsoleteTag = '1.0'; } }
}

tableextension 76451 "LT CKR Plain GF Gone" extends "LT CKR Plain GF"
{
    fields { field(76452; C; Integer) { } }
    keys { key(C; C) { ObsoleteState = Removed; ObsoleteReason = 'removed'; ObsoleteTag = '1.0'; } }
}

tableextension 76452 "LT CKR Three GF Gone" extends "LT CKR Three GF"
{
    fields { field(76452; C; Integer) { } field(76453; D; Integer) { } }
    keys
    {
        key(C; C) { ObsoleteState = Removed; ObsoleteReason = 'removed'; ObsoleteTag = '1.0'; }
        key(D; D) { ObsoleteState = Removed; ObsoleteReason = 'removed'; ObsoleteTag = '1.0'; }
    }
}

tableextension 76453 "LT CKR One LF Live" extends "LT CKR One LF"
{
    fields { field(76450; B; Integer) { } }
    keys { key(B; B) { } }
}

tableextension 76454 "LT CKR Plain LF Live" extends "LT CKR Plain LF"
{
    fields { field(76450; B; Integer) { } }
    keys { key(B; B) { } }
}

tableextension 76455 "LT CKR Three LF Live" extends "LT CKR Three LF"
{
    fields { field(76450; B; Integer) { } field(76451; E; Integer) { } }
    keys { key(B; B) { } key(E; E) { } }
}
