// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-permissions-on-database-objects
// Fixtures of PscCompose.al, PscWildcard.al and PscObjectTests.al: the permission sets and two extensions of them.
// AL facts: one set cannot both include and exclude the same set (AL0740), and a permissionsetextension has no
// ExcludedPermissionSets property (AL0124).

// includes and exclusions
permissionset 72656 "PSC EXCL" { Assignable = false; Permissions = tabledata "PSC T2" = IMD, tabledata "PSC T3" = IMD; }
permissionset 72657 "PSC BASE" { Assignable = false; Permissions = tabledata "PSC T1" = RIMD, tabledata "PSC T2" = RIMD; }
permissionset 72658 "PSC NARROW" { Assignable = true; IncludedPermissionSets = "D365 READ", "PSC BASE"; ExcludedPermissionSets = "PSC EXCL"; }
permissionset 72659 "PSC SIBLING" { Assignable = false; Permissions = tabledata "PSC T3" = RIMD; }
permissionset 72660 "PSC A" { Assignable = true; IncludedPermissionSets = "PSC NARROW", "PSC SIBLING"; }
permissionset 72661 "PSC EXCL2" { Assignable = false; Permissions = tabledata "PSC T1" = D, tabledata "PSC T6" = D; }
permissionset 72662 "PSC BASE2" { Assignable = false; Permissions = tabledata "PSC T6" = RIMD; }
permissionset 72663 "PSC OUTER" { Assignable = false; IncludedPermissionSets = "PSC NARROW", "PSC BASE2"; ExcludedPermissionSets = "PSC EXCL2"; }
permissionset 72664 "PSC B" { Assignable = true; IncludedPermissionSets = "PSC OUTER", "PSC SIBLING"; }
permissionset 72665 "PSC GRANTEX" { Assignable = true; Permissions = tabledata "PSC T2" = IMD, tabledata "PSC T3" = IMD; }

// exclusions from Microsoft sets
permissionset 72666 "PSC AUTH" { Assignable = false; Permissions = tabledata "User Setup" = IMD, tabledata "Approval Entry" = IMD; }
permissionset 72667 "PSC HARD" { Assignable = true; IncludedPermissionSets = "D365 BUS FULL ACCESS"; ExcludedPermissionSets = "PSC AUTH"; }
permissionset 72668 "PSC ENGI" { Assignable = true; Permissions = tabledata "User Setup" = imd, tabledata "Approval Entry" = imd; }
permissionset 72669 "PSC ENGD" { Assignable = true; Permissions = tabledata "User Setup" = IMD, tabledata "Approval Entry" = IMD; }
permissionset 72670 "PSC AUTHRW" { Assignable = false; Permissions = tabledata "User Setup" = RIMD, tabledata "Approval Entry" = RIMD, tabledata "No. Series" = RIMD; }
permissionset 72671 "PSC BASICX" { Assignable = true; IncludedPermissionSets = "D365 BASIC"; ExcludedPermissionSets = "PSC AUTHRW"; }
permissionset 72672 "PSC BUSW" { Assignable = true; IncludedPermissionSets = "D365 BUS FULL ACCESS"; }
permissionset 72673 "PSC BASICW" { Assignable = true; IncludedPermissionSets = "D365 BASIC"; }
permissionset 72674 "PSC MSEX" { Assignable = true; Permissions = tabledata "User Setup" = RIMD, tabledata "No. Series" = RIMD, tabledata "PSC T1" = RIMD; ExcludedPermissionSets = "D365 BASIC"; }
permissionset 72675 "PSC SIBUS" { Assignable = true; IncludedPermissionSets = "PSC HARD", "PSC ENGD"; }

// excluded sets that include or exclude sets
permissionset 72676 "PSC BASE3" { Assignable = false; Permissions = tabledata "PSC T1" = RIMD, tabledata "PSC T2" = RIMD, tabledata "PSC T3" = RIMD, tabledata "PSC T4" = RIMD, tabledata "PSC T5" = RIMD; }
permissionset 72677 "PSC E1" { Assignable = false; Permissions = tabledata "PSC T1" = RIMD; }
permissionset 72678 "PSC E2" { Assignable = false; Permissions = tabledata "PSC T2" = RIMD; IncludedPermissionSets = "PSC E1"; }
permissionset 72679 "PSC E3" { Assignable = false; Permissions = tabledata "PSC T3" = RIMD; IncludedPermissionSets = "PSC E2"; }
permissionset 72680 "PSC X2" { Assignable = true; IncludedPermissionSets = "PSC BASE3"; ExcludedPermissionSets = "PSC E2"; }
permissionset 72681 "PSC X3" { Assignable = true; IncludedPermissionSets = "PSC BASE3"; ExcludedPermissionSets = "PSC E3"; }
permissionset 72682 "PSC E EX" { Assignable = false; Permissions = tabledata "PSC T1" = RIMD, tabledata "PSC T2" = RIMD; ExcludedPermissionSets = "PSC E1"; }
permissionset 72683 "PSC X EXSELF" { Assignable = true; IncludedPermissionSets = "PSC BASE3"; ExcludedPermissionSets = "PSC E EX"; }
permissionset 72684 "PSC L1" { Assignable = false; Permissions = tabledata "PSC T3" = RIMD; }
permissionset 72685 "PSC L2" { Assignable = false; Permissions = tabledata "PSC T2" = RIMD, tabledata "PSC T3" = RIMD; ExcludedPermissionSets = "PSC L1"; }
permissionset 72686 "PSC L3" { Assignable = false; Permissions = tabledata "PSC T1" = RIMD, tabledata "PSC T2" = RIMD, tabledata "PSC T3" = RIMD; ExcludedPermissionSets = "PSC L2"; }
permissionset 72687 "PSC X L3" { Assignable = true; IncludedPermissionSets = "PSC BASE3"; ExcludedPermissionSets = "PSC L3"; }
permissionset 72688 "PSC E INCX" { Assignable = false; Permissions = tabledata "PSC T4" = RIMD; IncludedPermissionSets = "PSC E EX"; }
permissionset 72689 "PSC X INCX" { Assignable = true; IncludedPermissionSets = "PSC BASE3"; ExcludedPermissionSets = "PSC E INCX"; }

// own grants excluded, one set included through two ways
permissionset 72690 "PSC SELF" { Assignable = true; Permissions = tabledata "PSC T1" = RIMD, tabledata "PSC T2" = RIMD; ExcludedPermissionSets = "PSC E1"; }
permissionset 72691 "PSC SELFINC" { Assignable = true; IncludedPermissionSets = "PSC SELF"; }
permissionset 72692 "PSC SELFSIB" { Assignable = true; IncludedPermissionSets = "PSC SELF", "PSC E1"; }
permissionset 72693 "PSC SELF2" { Assignable = true; Permissions = tabledata "PSC T1" = RIMD; IncludedPermissionSets = "PSC BASE"; ExcludedPermissionSets = "PSC E1"; }
permissionset 72694 "PSC D SHARED" { Assignable = false; Permissions = tabledata "PSC T1" = RIMD, tabledata "PSC T2" = RIMD; }
permissionset 72695 "PSC D L" { Assignable = true; IncludedPermissionSets = "PSC D SHARED"; ExcludedPermissionSets = "PSC E1"; }
permissionset 72696 "PSC D R" { Assignable = false; IncludedPermissionSets = "PSC D SHARED"; }
permissionset 72697 "PSC D TOP" { Assignable = true; IncludedPermissionSets = "PSC D L", "PSC D R"; }
permissionset 72698 "PSC D TOPX" { Assignable = true; IncludedPermissionSets = "PSC D L", "PSC D R"; ExcludedPermissionSets = "PSC E1"; }

// wildcards
permissionset 72699 "PSC W R" { Assignable = true; Permissions = tabledata * = R; }
permissionset 72700 "PSC W RIMD" { Assignable = false; Permissions = tabledata * = RIMD; }
permissionset 72701 "PSC W IND" { Assignable = false; Permissions = tabledata * = rimd; }
permissionset 72702 "PSC WX IMD" { Assignable = false; Permissions = tabledata * = IMD; }
permissionset 72703 "PSC WX R" { Assignable = false; Permissions = tabledata * = R; }
permissionset 72704 "PSC M1" { Assignable = false; Permissions = tabledata "PSC T1" = RIMD; }
permissionset 72705 "PSC M1 R" { Assignable = true; Permissions = tabledata "PSC T1" = R; }
permissionset 72706 "PSC M1 IMD" { Assignable = false; Permissions = tabledata "PSC T1" = IMD; }
permissionset 72707 "PSC W1" { Assignable = true; IncludedPermissionSets = "PSC W RIMD"; ExcludedPermissionSets = "PSC M1"; }
permissionset 72708 "PSC W2" { Assignable = true; IncludedPermissionSets = "PSC W RIMD"; ExcludedPermissionSets = "PSC M1 IMD"; }
permissionset 72709 "PSC W3" { Assignable = true; IncludedPermissionSets = "PSC W R"; ExcludedPermissionSets = "PSC M1"; }
permissionset 72710 "PSC W4" { Assignable = true; IncludedPermissionSets = "PSC W RIMD"; ExcludedPermissionSets = "PSC WX IMD"; }
permissionset 72711 "PSC W5" { Assignable = true; IncludedPermissionSets = "PSC W RIMD"; ExcludedPermissionSets = "PSC WX R"; }
permissionset 72712 "PSC W6" { Assignable = true; IncludedPermissionSets = "PSC BASE3"; ExcludedPermissionSets = "PSC WX R"; }
permissionset 72713 "PSC W7" { Assignable = true; IncludedPermissionSets = "PSC BASE3"; ExcludedPermissionSets = "PSC W RIMD"; }
permissionset 72714 "PSC W10" { Assignable = true; IncludedPermissionSets = "PSC W R", "PSC M1"; ExcludedPermissionSets = "PSC M1 IMD"; }

// indirect levels
permissionset 72715 "PSC IND" { Assignable = true; Permissions = tabledata "PSC T1" = rimd, tabledata "PSC T2" = rimd; }
permissionset 72716 "PSC DIR" { Assignable = true; Permissions = tabledata "PSC T1" = RIMD, tabledata "PSC T2" = RIMD; }
permissionset 72717 "PSC XD" { Assignable = false; Permissions = tabledata "PSC T1" = RIMD; }
permissionset 72718 "PSC XI" { Assignable = false; Permissions = tabledata "PSC T1" = rimd; }
permissionset 72719 "PSC I1" { Assignable = true; IncludedPermissionSets = "PSC IND"; ExcludedPermissionSets = "PSC XD"; }
permissionset 72720 "PSC I2" { Assignable = true; IncludedPermissionSets = "PSC DIR"; ExcludedPermissionSets = "PSC XI"; }
permissionset 72721 "PSC I3" { Assignable = true; IncludedPermissionSets = "PSC IND"; ExcludedPermissionSets = "PSC XI"; }
permissionset 72722 "PSC I5" { Assignable = true; IncludedPermissionSets = "PSC W RIMD"; ExcludedPermissionSets = "PSC XI"; }
permissionset 72723 "PSC I6" { Assignable = true; IncludedPermissionSets = "PSC DIR"; ExcludedPermissionSets = "PSC W IND"; }
permissionset 72724 "PSC I7" { Assignable = true; IncludedPermissionSets = "PSC W IND"; ExcludedPermissionSets = "PSC M1"; }
permissionset 72725 "PSC I8" { Assignable = true; IncludedPermissionSets = "PSC W IND"; ExcludedPermissionSets = "PSC XI"; }

// codeunits, reports and pages
permissionset 72726 "PSC G1" { Assignable = false; Permissions = codeunit "PSC K1E" = X, codeunit "PSC K1O" = X, report "PSC R K1E" = X, report "PSC R K1O" = X, page "PSC P K1E" = X, page "PSC P K1O" = X; }
permissionset 72727 "PSC X1" { Assignable = false; Permissions = codeunit "PSC K1E" = X, report "PSC R K1E" = X, page "PSC P K1E" = X; }
permissionset 72728 "PSC H1" { Assignable = true; IncludedPermissionSets = "PSC G1"; ExcludedPermissionSets = "PSC X1"; }
permissionset 72729 "PSC G2" { Assignable = false; Permissions = codeunit "PSC K2E" = X, codeunit "PSC K2O" = X; }
permissionset 72730 "PSC X2O" { Assignable = false; Permissions = codeunit "PSC K2E" = X; }
permissionset 72731 "PSC H2" { Assignable = false; IncludedPermissionSets = "PSC G2"; ExcludedPermissionSets = "PSC X2O"; }
permissionset 72740 "PSC H2SIB" { Assignable = true; IncludedPermissionSets = "PSC H2", "PSC X2O"; }
permissionset 72741 "PSC G3" { Assignable = false; Permissions = codeunit "PSC K3E" = X, codeunit "PSC K3O" = X; }
permissionset 72742 "PSC X3O" { Assignable = true; Permissions = codeunit "PSC K3E" = X; }
permissionset 72743 "PSC H3" { Assignable = true; IncludedPermissionSets = "PSC G3"; ExcludedPermissionSets = "PSC X3O"; }
permissionset 72744 "PSC G4" { Assignable = false; Permissions = codeunit "PSC K4E" = X, codeunit "PSC K4O" = X; }
permissionset 72745 "PSC X4O" { Assignable = true; Permissions = codeunit "PSC K4E" = X; }
permissionset 72746 "PSC H4" { Assignable = true; IncludedPermissionSets = "PSC G4"; ExcludedPermissionSets = "PSC X4O"; }
permissionset 72747 "PSC WOBJ" { Assignable = false; Permissions = codeunit * = X, report * = X, page * = X; }
permissionset 72748 "PSC X5O" { Assignable = false; Permissions = codeunit "PSC K5E" = X, report "PSC R K5E" = X, page "PSC P K5E" = X; }
permissionset 72749 "PSC H5" { Assignable = true; IncludedPermissionSets = "PSC WOBJ"; ExcludedPermissionSets = "PSC X5O"; }
permissionset 72750 "PSC G7" { Assignable = false; Permissions = codeunit "PSC K7E" = X, codeunit "PSC K7O" = X; }
permissionset 72751 "PSC X7O" { Assignable = false; Permissions = codeunit "PSC K7E" = X; }
permissionset 72752 "PSC H7" { Assignable = true; IncludedPermissionSets = "PSC G7"; ExcludedPermissionSets = "PSC X7O"; }

// targets of the two extensions
permissionset 72732 "PSC EB" { Assignable = false; Permissions = tabledata "PSC T1" = RIMD; }
permissionset 72733 "PSC ETGT" { Assignable = true; Permissions = tabledata "PSC T2" = RIMD; IncludedPermissionSets = "PSC EB"; ExcludedPermissionSets = "PSC ECUT"; }
permissionset 72734 "PSC EADD" { Assignable = false; Permissions = tabledata "PSC T3" = RIMD; }
permissionset 72735 "PSC ECUT" { Assignable = false; Permissions = tabledata "PSC T1" = RIMD, tabledata "PSC T3" = RIMD, tabledata "PSC T5" = RIMD; }
permissionset 72736 "PSC EWRAP" { Assignable = true; IncludedPermissionSets = "PSC ETGT"; }
permissionset 72737 "PSC EWRAPSIB" { Assignable = true; IncludedPermissionSets = "PSC ETGT", "PSC EB"; }
permissionset 72738 "PSC ECUT2" { Assignable = false; Permissions = tabledata "PSC T1" = RIMD; }
permissionset 72739 "PSC EHOLD" { Assignable = true; IncludedPermissionSets = "PSC BASE3"; ExcludedPermissionSets = "PSC ECUT2"; }

permissionsetextension 72656 "PSC ETGT EXT" extends "PSC ETGT"
{
    IncludedPermissionSets = "PSC EADD";
    Permissions = tabledata "PSC T4" = RIMD, tabledata "PSC T5" = RIMD;
}

permissionsetextension 72657 "PSC ECUT2 EXT" extends "PSC ECUT2"
{
    Permissions = tabledata "PSC T2" = RIMD;
}

// "* = R" minus an indirect read on one table
permissionset 72753 "PSC XR I" { Assignable = false; Permissions = tabledata "PSC T1" = r; }
permissionset 72754 "PSC W8" { Assignable = true; IncludedPermissionSets = "PSC W R"; ExcludedPermissionSets = "PSC XR I"; }

// reports alone
permissionset 72755 "PSC RN1" { Assignable = true; Permissions = report "PSC R N1A" = X, report "PSC R N1B" = X; }
permissionset 72756 "PSC RG2" { Assignable = false; Permissions = report "PSC R N2A" = X, report "PSC R N2B" = X; }
permissionset 72757 "PSC RX2" { Assignable = false; Permissions = report "PSC R N2A" = X; }
permissionset 72758 "PSC RH2" { Assignable = true; IncludedPermissionSets = "PSC RG2"; ExcludedPermissionSets = "PSC RX2"; }
permissionset 72759 "PSC RG3" { Assignable = false; Permissions = report "PSC R N3A" = X, report "PSC R N3B" = X; }
permissionset 72760 "PSC RX3" { Assignable = false; Permissions = report "PSC R N3A" = X; }
permissionset 72761 "PSC RH3" { Assignable = true; IncludedPermissionSets = "PSC RG3"; ExcludedPermissionSets = "PSC RX3"; }

// indirect execute only
permissionset 72762 "PSC EI XO" { Assignable = true; Permissions = codeunit "PSC XO D" = x, codeunit "PSC XO V" = x, report "PSC R XO" = x, page "PSC P XO" = x, codeunit "PSC Caller" = X; }
// direct minus indirect
permissionset 72763 "PSC EI GMX" { Assignable = false; Permissions = codeunit "PSC MX D" = X, codeunit "PSC MX V" = X, report "PSC R MX" = X, page "PSC P MX" = X; }
permissionset 72764 "PSC EI XMX" { Assignable = false; Permissions = codeunit "PSC MX D" = x, codeunit "PSC MX V" = x, report "PSC R MX" = x, page "PSC P MX" = x; }
permissionset 72765 "PSC EI MX" { Assignable = true; IncludedPermissionSets = "PSC EI GMX"; ExcludedPermissionSets = "PSC EI XMX"; Permissions = codeunit "PSC Caller" = X; }
// indirect minus direct
permissionset 72766 "PSC EI GXM" { Assignable = false; Permissions = codeunit "PSC XM D" = x, codeunit "PSC XM V" = x; }
permissionset 72767 "PSC EI XXM" { Assignable = false; Permissions = codeunit "PSC XM D" = X, codeunit "PSC XM V" = X; }
permissionset 72768 "PSC EI XM" { Assignable = true; IncludedPermissionSets = "PSC EI GXM"; ExcludedPermissionSets = "PSC EI XXM"; Permissions = codeunit "PSC Caller" = X; }
// indirect minus indirect
permissionset 72769 "PSC EI GXX" { Assignable = false; Permissions = codeunit "PSC XX D" = x, codeunit "PSC XX V" = x; }
permissionset 72770 "PSC EI XXX" { Assignable = false; Permissions = codeunit "PSC XX D" = x, codeunit "PSC XX V" = x; }
permissionset 72771 "PSC EI XX" { Assignable = true; IncludedPermissionSets = "PSC EI GXX"; ExcludedPermissionSets = "PSC EI XXX"; Permissions = codeunit "PSC Caller" = X; }
// the caller with a direct grant, and with no grant on the target
permissionset 72772 "PSC EI CTL" { Assignable = true; Permissions = codeunit "PSC Caller" = X, codeunit "PSC GX V" = X; }
