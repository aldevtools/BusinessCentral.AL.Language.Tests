// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-tablerelation-property
// Scope: in-scope
// Fixture of the Field.RelationFieldNo probe of FlowField formulas and modify() where() shapes (al-runner 10396): a table extension of
// XApp A's "R296 XA Host" whose modify() gives a field a relation (G* fields) or adds one to a field that already has one (A* fields),
// for each where() shape and `if` branch, onto a table of this app (ABAB) and of XApp A (AAAB).

tableextension 50326 "R296 Host Ext" extends "R296 XA Host"
{
    fields
    {
        // abab: the related table is this app's "R296 Code20Key"
        modify(GN_ABAB) { TableRelation = "R296 Code20Key"; }
        modify(GC_ABAB) { TableRelation = "R296 Code20Key" where(Tag = const('A')); }
        modify(GF_ABAB) { TableRelation = "R296 Code20Key" where(Tag = field(Grp)); }
        modify(GL_ABAB) { TableRelation = "R296 Code20Key" where(Tag = filter('A*')); }
        modify(GCC_ABAB) { TableRelation = "R296 Code20Key" where(Tag = const('A'), Tag2 = const('B')); }
        modify(GFF_ABAB) { TableRelation = "R296 Code20Key" where(Tag = field(Grp), Tag2 = field("No.")); }
        modify(GLL_ABAB) { TableRelation = "R296 Code20Key" where(Tag = filter('A*'), Tag2 = filter('B*')); }
        modify(GCF_ABAB) { TableRelation = "R296 Code20Key" where(Tag = const('A'), Tag2 = field(Grp)); }
        modify(GCL_ABAB) { TableRelation = "R296 Code20Key" where(Tag = const('A'), Tag2 = filter('B*')); }
        modify(GFL_ABAB) { TableRelation = "R296 Code20Key" where(Tag = field(Grp), Tag2 = filter('B*')); }
        modify(GCFL_ABAB) { TableRelation = "R296 Code20Key" where(Tag = const('A'), Tag2 = field(Grp), Tag3 = filter('B*')); }
        modify(GIF_ABAB) { TableRelation = if (Kind = const(A)) "R296 Code20Key"; }
        modify(GIFC_ABAB) { TableRelation = if (Kind = const(A)) "R296 Code20Key" where(Tag = const('A')); }

        // aaab: the related table is the base app's "R296 XA Other"
        modify(GN_AAAB) { TableRelation = "R296 XA Other"; }
        modify(GC_AAAB) { TableRelation = "R296 XA Other" where(Tag = const('A')); }
        modify(GF_AAAB) { TableRelation = "R296 XA Other" where(Tag = field(Grp)); }
        modify(GL_AAAB) { TableRelation = "R296 XA Other" where(Tag = filter('A*')); }
        modify(GCC_AAAB) { TableRelation = "R296 XA Other" where(Tag = const('A'), Tag2 = const('B')); }
        modify(GFF_AAAB) { TableRelation = "R296 XA Other" where(Tag = field(Grp), Tag2 = field("No.")); }
        modify(GLL_AAAB) { TableRelation = "R296 XA Other" where(Tag = filter('A*'), Tag2 = filter('B*')); }
        modify(GCF_AAAB) { TableRelation = "R296 XA Other" where(Tag = const('A'), Tag2 = field(Grp)); }
        modify(GCL_AAAB) { TableRelation = "R296 XA Other" where(Tag = const('A'), Tag2 = filter('B*')); }
        modify(GFL_AAAB) { TableRelation = "R296 XA Other" where(Tag = field(Grp), Tag2 = filter('B*')); }
        modify(GCFL_AAAB) { TableRelation = "R296 XA Other" where(Tag = const('A'), Tag2 = field(Grp), Tag3 = filter('B*')); }
        modify(GIF_AAAB) { TableRelation = if (Kind = const(A)) "R296 XA Other"; }
        modify(GIFC_AAAB) { TableRelation = if (Kind = const(A)) "R296 XA Other" where(Tag = const('A')); }

        // abab, the field already has TableRelation = "R296 XA Code20Key"
        modify(AN_ABAB) { TableRelation = "R296 Code20Key"; }
        modify(AC_ABAB) { TableRelation = "R296 Code20Key" where(Tag = const('A')); }
        modify(AF_ABAB) { TableRelation = "R296 Code20Key" where(Tag = field(Grp)); }
        modify(AL_ABAB) { TableRelation = "R296 Code20Key" where(Tag = filter('A*')); }
        modify(ACC_ABAB) { TableRelation = "R296 Code20Key" where(Tag = const('A'), Tag2 = const('B')); }
        modify(AFF_ABAB) { TableRelation = "R296 Code20Key" where(Tag = field(Grp), Tag2 = field("No.")); }
        modify(ALL_ABAB) { TableRelation = "R296 Code20Key" where(Tag = filter('A*'), Tag2 = filter('B*')); }
        modify(ACF_ABAB) { TableRelation = "R296 Code20Key" where(Tag = const('A'), Tag2 = field(Grp)); }
        modify(ACL_ABAB) { TableRelation = "R296 Code20Key" where(Tag = const('A'), Tag2 = filter('B*')); }
        modify(AFL_ABAB) { TableRelation = "R296 Code20Key" where(Tag = field(Grp), Tag2 = filter('B*')); }
        modify(ACFL_ABAB) { TableRelation = "R296 Code20Key" where(Tag = const('A'), Tag2 = field(Grp), Tag3 = filter('B*')); }
        modify(AIF_ABAB) { TableRelation = if (Kind = const(A)) "R296 Code20Key"; }
        modify(AIFC_ABAB) { TableRelation = if (Kind = const(A)) "R296 Code20Key" where(Tag = const('A')); }

        // aaab, the field already has TableRelation = "R296 XA Code20Key"
        modify(AN_AAAB) { TableRelation = "R296 XA Other"; }
        modify(AC_AAAB) { TableRelation = "R296 XA Other" where(Tag = const('A')); }
        modify(AF_AAAB) { TableRelation = "R296 XA Other" where(Tag = field(Grp)); }
        modify(AL_AAAB) { TableRelation = "R296 XA Other" where(Tag = filter('A*')); }
        modify(ACC_AAAB) { TableRelation = "R296 XA Other" where(Tag = const('A'), Tag2 = const('B')); }
        modify(AFF_AAAB) { TableRelation = "R296 XA Other" where(Tag = field(Grp), Tag2 = field("No.")); }
        modify(ALL_AAAB) { TableRelation = "R296 XA Other" where(Tag = filter('A*'), Tag2 = filter('B*')); }
        modify(ACF_AAAB) { TableRelation = "R296 XA Other" where(Tag = const('A'), Tag2 = field(Grp)); }
        modify(ACL_AAAB) { TableRelation = "R296 XA Other" where(Tag = const('A'), Tag2 = filter('B*')); }
        modify(AFL_AAAB) { TableRelation = "R296 XA Other" where(Tag = field(Grp), Tag2 = filter('B*')); }
        modify(ACFL_AAAB) { TableRelation = "R296 XA Other" where(Tag = const('A'), Tag2 = field(Grp), Tag3 = filter('B*')); }
        modify(AIF_AAAB) { TableRelation = if (Kind = const(A)) "R296 XA Other"; }
        modify(AIFC_AAAB) { TableRelation = if (Kind = const(A)) "R296 XA Other" where(Tag = const('A')); }
    }
}
