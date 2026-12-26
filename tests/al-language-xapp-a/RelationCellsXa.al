// Fixtures of the Field.RelationFieldNo probe of FlowField formulas and modify() where() shapes (al-runner 10396): related tables for
// TableRelations declared in the main test app, and a host table whose fields the main app's table extension modifies.
// No code uses these tables; only their Field rows are read.
table 50602 "R296 XA IntKey"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; "No."; Integer) { }
        field(2; Tag; Code[20]) { }
    }
    keys { key(PK; "No.") { Clustered = true; } }
}

table 50603 "R296 XA Code20Key"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; "Code"; Code[20]) { }
        field(2; Tag; Code[20]) { }
        field(3; Tag2; Code[20]) { }
        field(4; Tag3; Code[20]) { }
    }
    keys { key(PK; "Code") { Clustered = true; } }
}

table 50604 "R296 XA DecKey"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; Amount; Decimal) { }
        field(2; Tag; Code[20]) { }
    }
    keys { key(PK; Amount) { Clustered = true; } }
}

table 50605 "R296 XA BoolKey"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; Flag; Boolean) { }
        field(2; Tag; Code[20]) { }
    }
    keys { key(PK; Flag) { Clustered = true; } }
}

// Related table of the relation that the main app's modify() adds or gives (pattern aaab).
table 50601 "R296 XA Other"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; "Code"; Code[20]) { }
        field(2; Tag; Code[20]) { }
        field(3; Tag2; Code[20]) { }
        field(4; Tag3; Code[20]) { }
    }
    keys { key(PK; "Code") { Clustered = true; } }
}

table 50600 "R296 XA Host"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; "No."; Code[20]) { }
        field(2; Kind; Option) { OptionMembers = A,B; }
        field(3; Grp; Code[20]) { }
        // abab, no base relation
        field(10; GN_ABAB; Code[20]) { }
        field(11; GC_ABAB; Code[20]) { }
        field(12; GF_ABAB; Code[20]) { }
        field(13; GL_ABAB; Code[20]) { }
        field(14; GCC_ABAB; Code[20]) { }
        field(15; GFF_ABAB; Code[20]) { }
        field(16; GLL_ABAB; Code[20]) { }
        field(17; GCF_ABAB; Code[20]) { }
        field(18; GCL_ABAB; Code[20]) { }
        field(19; GFL_ABAB; Code[20]) { }
        field(20; GCFL_ABAB; Code[20]) { }
        field(21; GIF_ABAB; Code[20]) { }
        field(22; GIFC_ABAB; Code[20]) { }
        // aaab, no base relation
        field(30; GN_AAAB; Code[20]) { }
        field(31; GC_AAAB; Code[20]) { }
        field(32; GF_AAAB; Code[20]) { }
        field(33; GL_AAAB; Code[20]) { }
        field(34; GCC_AAAB; Code[20]) { }
        field(35; GFF_AAAB; Code[20]) { }
        field(36; GLL_AAAB; Code[20]) { }
        field(37; GCF_AAAB; Code[20]) { }
        field(38; GCL_AAAB; Code[20]) { }
        field(39; GFL_AAAB; Code[20]) { }
        field(40; GCFL_AAAB; Code[20]) { }
        field(41; GIF_AAAB; Code[20]) { }
        field(42; GIFC_AAAB; Code[20]) { }
        // abab, base relation
        field(50; AN_ABAB; Code[20]) { TableRelation = "R296 XA Code20Key"; }
        field(51; AC_ABAB; Code[20]) { TableRelation = "R296 XA Code20Key"; }
        field(52; AF_ABAB; Code[20]) { TableRelation = "R296 XA Code20Key"; }
        field(53; AL_ABAB; Code[20]) { TableRelation = "R296 XA Code20Key"; }
        field(54; ACC_ABAB; Code[20]) { TableRelation = "R296 XA Code20Key"; }
        field(55; AFF_ABAB; Code[20]) { TableRelation = "R296 XA Code20Key"; }
        field(56; ALL_ABAB; Code[20]) { TableRelation = "R296 XA Code20Key"; }
        field(57; ACF_ABAB; Code[20]) { TableRelation = "R296 XA Code20Key"; }
        field(58; ACL_ABAB; Code[20]) { TableRelation = "R296 XA Code20Key"; }
        field(59; AFL_ABAB; Code[20]) { TableRelation = "R296 XA Code20Key"; }
        field(60; ACFL_ABAB; Code[20]) { TableRelation = "R296 XA Code20Key"; }
        field(61; AIF_ABAB; Code[20]) { TableRelation = "R296 XA Code20Key"; }
        field(62; AIFC_ABAB; Code[20]) { TableRelation = "R296 XA Code20Key"; }
        // aaab, base relation
        field(70; AN_AAAB; Code[20]) { TableRelation = "R296 XA Code20Key"; }
        field(71; AC_AAAB; Code[20]) { TableRelation = "R296 XA Code20Key"; }
        field(72; AF_AAAB; Code[20]) { TableRelation = "R296 XA Code20Key"; }
        field(73; AL_AAAB; Code[20]) { TableRelation = "R296 XA Code20Key"; }
        field(74; ACC_AAAB; Code[20]) { TableRelation = "R296 XA Code20Key"; }
        field(75; AFF_AAAB; Code[20]) { TableRelation = "R296 XA Code20Key"; }
        field(76; ALL_AAAB; Code[20]) { TableRelation = "R296 XA Code20Key"; }
        field(77; ACF_AAAB; Code[20]) { TableRelation = "R296 XA Code20Key"; }
        field(78; ACL_AAAB; Code[20]) { TableRelation = "R296 XA Code20Key"; }
        field(79; AFL_AAAB; Code[20]) { TableRelation = "R296 XA Code20Key"; }
        field(80; ACFL_AAAB; Code[20]) { TableRelation = "R296 XA Code20Key"; }
        field(81; AIF_AAAB; Code[20]) { TableRelation = "R296 XA Code20Key"; }
        field(82; AIFC_AAAB; Code[20]) { TableRelation = "R296 XA Code20Key"; }
    }
    keys { key(PK; "No.") { Clustered = true; } }
}
