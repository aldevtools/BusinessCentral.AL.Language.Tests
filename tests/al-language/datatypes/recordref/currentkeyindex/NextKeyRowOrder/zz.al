// Second by path: see aa.al.
tableextension 76444 "LT CKR One GF Live" extends "LT CKR One GF"
{
    fields { field(76450; B; Integer) { } }
    keys { key(B; B) { } }
}

tableextension 76445 "LT CKR Plain GF Live" extends "LT CKR Plain GF"
{
    fields { field(76450; B; Integer) { } }
    keys { key(B; B) { } }
}

tableextension 76446 "LT CKR Three GF Live" extends "LT CKR Three GF"
{
    fields { field(76450; B; Integer) { } field(76451; E; Integer) { } }
    keys { key(B; B) { } key(E; E) { } }
}

tableextension 76447 "LT CKR One LF Gone" extends "LT CKR One LF"
{
    fields { field(76452; C; Integer) { } }
    keys { key(C; C) { ObsoleteState = Removed; ObsoleteReason = 'removed'; ObsoleteTag = '1.0'; } }
}

tableextension 76448 "LT CKR Plain LF Gone" extends "LT CKR Plain LF"
{
    fields { field(76452; C; Integer) { } }
    keys { key(C; C) { ObsoleteState = Removed; ObsoleteReason = 'removed'; ObsoleteTag = '1.0'; } }
}

tableextension 76449 "LT CKR Three LF Gone" extends "LT CKR Three LF"
{
    fields { field(76452; C; Integer) { } field(76453; D; Integer) { } }
    keys
    {
        key(C; C) { ObsoleteState = Removed; ObsoleteReason = 'removed'; ObsoleteTag = '1.0'; }
        key(D; D) { ObsoleteState = Removed; ObsoleteReason = 'removed'; ObsoleteTag = '1.0'; }
    }
}
