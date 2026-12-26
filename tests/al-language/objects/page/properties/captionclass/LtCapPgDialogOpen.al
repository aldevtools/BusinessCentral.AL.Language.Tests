// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-captionclass-property
// Scope: in-scope
// Fixtures used: own pages of LtCapPgPages.al, log 97721, resolver 97722; translation units in the de-DE file
// CaptionClass of fields at the open of a page, by PageType (StandardDialog, NavigatePage, ConfirmationDialog, RoleCenter) and way of opening
// Each assert names its cell: Pg_<page>_<way>_<language>; V OpenView, E OpenEdit, N OpenNew, T Page.Run, R Page.Run with a
// record, M Page.RunModal. open = resolver events of the open (each listed once), runs = expression runs of the open (e with a
// blank record, r with the row), main / lines / fact = field captions per page part, read = events and runs of those reads.
// Not covered: a RoleCenter through Page.Run (NullReferenceException in the platform) or RunModal (its handler is not called), and a
// ConfirmationDialog opened by anything but RunModal.
// Probe: written against real BC 28.5 (al-runner issue 11286).
// The *_EmptyTable tests are the same cells over a source table with no row.
// BC versions: 27.0+

codeunit 97726 "LT CapPg Dialog Open"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Log: Codeunit "LT CapPg Log";
        Out: Text;
        EmptyTable: Boolean;

    [Test]
    [HandlerFunctions('RdStdDialogH')]
    procedure StandardDialogPage_Open_CaptionClassByWay_Lang1033()
    begin
        OpenStdDialog('V', 1033);
        Check('OBS|open=[rxs@1033][rxn@1033][rxe@1033][rls@1033] runs=rXS e=12 rXN e=12 rXT e=12 rX3 e=12 rXE e=12 rXS r=1 rXN r=1 rXT r=1 rX3 r=1 rXE r=1 |main:XS=answer rxs 1033;XN=LTCPQ,rxn;XT=rxt nocomma;X3=rx3 three;XE=;LS=answer rls 1033;CP=rCP cap;|read=', 'Pg_StdDialog_V_1033');
        OpenStdDialog('E', 1033);
        Check('OBS|open=[rxs@1033][rxn@1033][rxe@1033][rls@1033] runs=rXS e=12 rXN e=12 rXT e=12 rX3 e=12 rXE e=12 rXS r=1 rXN r=1 rXT r=1 rX3 r=1 rXE r=1 |main:XS=answer rxs 1033;XN=LTCPQ,rxn;XT=rxt nocomma;X3=rx3 three;XE=;LS=answer rls 1033;CP=rCP cap;|read=', 'Pg_StdDialog_E_1033');
        OpenStdDialog('N', 1033);
        Check('OBS|open=[rxs@1033][rxn@1033][rxe@1033][rls@1033] runs=rXS e=12 rXN e=12 rXT e=12 rX3 e=12 rXE e=12 rXS r=1 rXN r=1 rXT r=1 rX3 r=1 rXE r=1 |main:XS=answer rxs 1033;XN=LTCPQ,rxn;XT=rxt nocomma;X3=rx3 three;XE=;LS=answer rls 1033;CP=rCP cap;|read=', 'Pg_StdDialog_N_1033');
        OpenStdDialog('T', 1033);
        Check('OBS|open=[rxs@1033][rxn@1033][rxe@1033][rls@1033] runs=rXS e=13 rXN e=13 rXT e=13 rX3 e=13 rXE e=13 rXS r=1 rXN r=1 rXT r=1 rX3 r=1 rXE r=1 |main:XS=answer rxs 1033;XN=LTCPQ,rxn;XT=rxt nocomma;X3=rx3 three;XE=;LS=answer rls 1033;CP=rCP cap;|read=', 'Pg_StdDialog_T_1033');
        OpenStdDialog('R', 1033);
        Check('OBS|open=[rxs@1033][rxn@1033][rxe@1033][rls@1033] runs=rXS e=12 rXN e=12 rXT e=12 rX3 e=12 rXE e=12 rXS r=2 rXN r=2 rXT r=2 rX3 r=2 rXE r=2 |main:XS=answer rxs 1033;XN=LTCPQ,rxn;XT=rxt nocomma;X3=rx3 three;XE=;LS=answer rls 1033;CP=rCP cap;|read=', 'Pg_StdDialog_R_1033');
        OpenStdDialog('M', 1033);
        Check('OBS|open=[rxs@1033][rxn@1033][rxe@1033][rls@1033] runs=rXS e=14 rXN e=14 rXT e=14 rX3 e=14 rXE e=14 rXS r=1 rXN r=1 rXT r=1 rX3 r=1 rXE r=1 |main:XS=answer rxs 1033;XN=LTCPQ,rxn;XT=rxt nocomma;X3=rx3 three;XE=;LS=answer rls 1033;CP=rCP cap;|read=', 'Pg_StdDialog_M_1033');
    end;

    [Test]
    [HandlerFunctions('RdStdDialogH')]
    procedure StandardDialogPage_Open_CaptionClassByWay_Lang1031()
    begin
        OpenStdDialog('V', 1031);
        Check('OBS|open=[rxs@1031][rxn@1031][rxe@1031][rls@1031] runs=rXS e=12 rXN e=12 rXT e=12 rX3 e=12 rXE e=12 rXS r=1 rXN r=1 rXT r=1 rX3 r=1 rXE r=1 |main:XS=answer rxs 1031;XN=LTCPQ,rxn;XT=rxt nocomma;X3=rx3 three;XE=;LS=answer rls 1031;CP=rCP cap [DE];|read=', 'Pg_StdDialog_V_1031');
        OpenStdDialog('E', 1031);
        Check('OBS|open=[rxs@1031][rxn@1031][rxe@1031][rls@1031] runs=rXS e=12 rXN e=12 rXT e=12 rX3 e=12 rXE e=12 rXS r=1 rXN r=1 rXT r=1 rX3 r=1 rXE r=1 |main:XS=answer rxs 1031;XN=LTCPQ,rxn;XT=rxt nocomma;X3=rx3 three;XE=;LS=answer rls 1031;CP=rCP cap [DE];|read=', 'Pg_StdDialog_E_1031');
        OpenStdDialog('N', 1031);
        Check('OBS|open=[rxs@1031][rxn@1031][rxe@1031][rls@1031] runs=rXS e=12 rXN e=12 rXT e=12 rX3 e=12 rXE e=12 rXS r=1 rXN r=1 rXT r=1 rX3 r=1 rXE r=1 |main:XS=answer rxs 1031;XN=LTCPQ,rxn;XT=rxt nocomma;X3=rx3 three;XE=;LS=answer rls 1031;CP=rCP cap [DE];|read=', 'Pg_StdDialog_N_1031');
        OpenStdDialog('T', 1031);
        Check('OBS|open=[rxs@1031][rxn@1031][rxe@1031][rls@1031] runs=rXS e=13 rXN e=13 rXT e=13 rX3 e=13 rXE e=13 rXS r=1 rXN r=1 rXT r=1 rX3 r=1 rXE r=1 |main:XS=answer rxs 1031;XN=LTCPQ,rxn;XT=rxt nocomma;X3=rx3 three;XE=;LS=answer rls 1031;CP=rCP cap [DE];|read=', 'Pg_StdDialog_T_1031');
        OpenStdDialog('R', 1031);
        Check('OBS|open=[rxs@1031][rxn@1031][rxe@1031][rls@1031] runs=rXS e=12 rXN e=12 rXT e=12 rX3 e=12 rXE e=12 rXS r=2 rXN r=2 rXT r=2 rX3 r=2 rXE r=2 |main:XS=answer rxs 1031;XN=LTCPQ,rxn;XT=rxt nocomma;X3=rx3 three;XE=;LS=answer rls 1031;CP=rCP cap [DE];|read=', 'Pg_StdDialog_R_1031');
        OpenStdDialog('M', 1031);
        Check('OBS|open=[rxs@1031][rxn@1031][rxe@1031][rls@1031] runs=rXS e=14 rXN e=14 rXT e=14 rX3 e=14 rXE e=14 rXS r=1 rXN r=1 rXT r=1 rX3 r=1 rXE r=1 |main:XS=answer rxs 1031;XN=LTCPQ,rxn;XT=rxt nocomma;X3=rx3 three;XE=;LS=answer rls 1031;CP=rCP cap [DE];|read=', 'Pg_StdDialog_M_1031');
    end;

    [Test]
    [HandlerFunctions('RdNavigateH')]
    procedure NavigatePagePage_Open_CaptionClassByWay_Lang1033()
    begin
        OpenNavigate('V', 1033);
        Check('OBS|open=[rxs@1033][rxn@1033][rxe@1033][rls@1033] runs=rXS e=12 rXN e=12 rXT e=12 rX3 e=12 rXE e=12 rXS r=1 rXN r=1 rXT r=1 rX3 r=1 rXE r=1 |main:XS=answer rxs 1033;XN=LTCPQ,rxn;XT=rxt nocomma;X3=rx3 three;XE=;LS=answer rls 1033;CP=rCP cap;|read=', 'Pg_Navigate_V_1033');
        OpenNavigate('E', 1033);
        Check('OBS|open=[rxs@1033][rxn@1033][rxe@1033][rls@1033] runs=rXS e=12 rXN e=12 rXT e=12 rX3 e=12 rXE e=12 rXS r=1 rXN r=1 rXT r=1 rX3 r=1 rXE r=1 |main:XS=answer rxs 1033;XN=LTCPQ,rxn;XT=rxt nocomma;X3=rx3 three;XE=;LS=answer rls 1033;CP=rCP cap;|read=', 'Pg_Navigate_E_1033');
        OpenNavigate('N', 1033);
        Check('OBS|open=[rxs@1033][rxn@1033][rxe@1033][rls@1033] runs=rXS e=12 rXN e=12 rXT e=12 rX3 e=12 rXE e=12 rXS r=1 rXN r=1 rXT r=1 rX3 r=1 rXE r=1 |main:XS=answer rxs 1033;XN=LTCPQ,rxn;XT=rxt nocomma;X3=rx3 three;XE=;LS=answer rls 1033;CP=rCP cap;|read=', 'Pg_Navigate_N_1033');
        OpenNavigate('T', 1033);
        Check('OBS|open=[rxs@1033][rxn@1033][rxe@1033][rls@1033] runs=rXS e=13 rXN e=13 rXT e=13 rX3 e=13 rXE e=13 rXS r=1 rXN r=1 rXT r=1 rX3 r=1 rXE r=1 |main:XS=answer rxs 1033;XN=LTCPQ,rxn;XT=rxt nocomma;X3=rx3 three;XE=;LS=answer rls 1033;CP=rCP cap;|read=', 'Pg_Navigate_T_1033');
        OpenNavigate('R', 1033);
        Check('OBS|open=[rxs@1033][rxn@1033][rxe@1033][rls@1033] runs=rXS e=12 rXN e=12 rXT e=12 rX3 e=12 rXE e=12 rXS r=2 rXN r=2 rXT r=2 rX3 r=2 rXE r=2 |main:XS=answer rxs 1033;XN=LTCPQ,rxn;XT=rxt nocomma;X3=rx3 three;XE=;LS=answer rls 1033;CP=rCP cap;|read=', 'Pg_Navigate_R_1033');
        OpenNavigate('M', 1033);
        Check('OBS|open=[rxs@1033][rxn@1033][rxe@1033][rls@1033] runs=rXS e=14 rXN e=14 rXT e=14 rX3 e=14 rXE e=14 rXS r=1 rXN r=1 rXT r=1 rX3 r=1 rXE r=1 |main:XS=answer rxs 1033;XN=LTCPQ,rxn;XT=rxt nocomma;X3=rx3 three;XE=;LS=answer rls 1033;CP=rCP cap;|read=', 'Pg_Navigate_M_1033');
    end;

    [Test]
    [HandlerFunctions('RdNavigateH')]
    procedure NavigatePagePage_Open_CaptionClassByWay_Lang1031()
    begin
        OpenNavigate('V', 1031);
        Check('OBS|open=[rxs@1031][rxn@1031][rxe@1031][rls@1031] runs=rXS e=12 rXN e=12 rXT e=12 rX3 e=12 rXE e=12 rXS r=1 rXN r=1 rXT r=1 rX3 r=1 rXE r=1 |main:XS=answer rxs 1031;XN=LTCPQ,rxn;XT=rxt nocomma;X3=rx3 three;XE=;LS=answer rls 1031;CP=rCP cap [DE];|read=', 'Pg_Navigate_V_1031');
        OpenNavigate('E', 1031);
        Check('OBS|open=[rxs@1031][rxn@1031][rxe@1031][rls@1031] runs=rXS e=12 rXN e=12 rXT e=12 rX3 e=12 rXE e=12 rXS r=1 rXN r=1 rXT r=1 rX3 r=1 rXE r=1 |main:XS=answer rxs 1031;XN=LTCPQ,rxn;XT=rxt nocomma;X3=rx3 three;XE=;LS=answer rls 1031;CP=rCP cap [DE];|read=', 'Pg_Navigate_E_1031');
        OpenNavigate('N', 1031);
        Check('OBS|open=[rxs@1031][rxn@1031][rxe@1031][rls@1031] runs=rXS e=12 rXN e=12 rXT e=12 rX3 e=12 rXE e=12 rXS r=1 rXN r=1 rXT r=1 rX3 r=1 rXE r=1 |main:XS=answer rxs 1031;XN=LTCPQ,rxn;XT=rxt nocomma;X3=rx3 three;XE=;LS=answer rls 1031;CP=rCP cap [DE];|read=', 'Pg_Navigate_N_1031');
        OpenNavigate('T', 1031);
        Check('OBS|open=[rxs@1031][rxn@1031][rxe@1031][rls@1031] runs=rXS e=13 rXN e=13 rXT e=13 rX3 e=13 rXE e=13 rXS r=1 rXN r=1 rXT r=1 rX3 r=1 rXE r=1 |main:XS=answer rxs 1031;XN=LTCPQ,rxn;XT=rxt nocomma;X3=rx3 three;XE=;LS=answer rls 1031;CP=rCP cap [DE];|read=', 'Pg_Navigate_T_1031');
        OpenNavigate('R', 1031);
        Check('OBS|open=[rxs@1031][rxn@1031][rxe@1031][rls@1031] runs=rXS e=12 rXN e=12 rXT e=12 rX3 e=12 rXE e=12 rXS r=2 rXN r=2 rXT r=2 rX3 r=2 rXE r=2 |main:XS=answer rxs 1031;XN=LTCPQ,rxn;XT=rxt nocomma;X3=rx3 three;XE=;LS=answer rls 1031;CP=rCP cap [DE];|read=', 'Pg_Navigate_R_1031');
        OpenNavigate('M', 1031);
        Check('OBS|open=[rxs@1031][rxn@1031][rxe@1031][rls@1031] runs=rXS e=14 rXN e=14 rXT e=14 rX3 e=14 rXE e=14 rXS r=1 rXN r=1 rXT r=1 rX3 r=1 rXE r=1 |main:XS=answer rxs 1031;XN=LTCPQ,rxn;XT=rxt nocomma;X3=rx3 three;XE=;LS=answer rls 1031;CP=rCP cap [DE];|read=', 'Pg_Navigate_M_1031');
    end;

    [Test]
    [HandlerFunctions('RdConfirmH')]
    procedure ConfirmationDialogPage_Open_CaptionClassByWay_Lang1033()
    begin
        OpenConfirm('M', 1033);
        Check('OBS|open=[rxs@1033][rxn@1033][rxe@1033][rls@1033] runs=rXS e=14 rXN e=14 rXT e=14 rX3 e=14 rXE e=14 rXS r=1 rXN r=1 rXT r=1 rX3 r=1 rXE r=1 |main:XS=answer rxs 1033;XN=LTCPQ,rxn;XT=rxt nocomma;X3=rx3 three;XE=;LS=answer rls 1033;CP=rCP cap;|read=', 'Pg_Confirm_M_1033');
    end;

    [Test]
    [HandlerFunctions('RdConfirmH')]
    procedure ConfirmationDialogPage_Open_CaptionClassByWay_Lang1031()
    begin
        OpenConfirm('M', 1031);
        Check('OBS|open=[rxs@1031][rxn@1031][rxe@1031][rls@1031] runs=rXS e=14 rXN e=14 rXT e=14 rX3 e=14 rXE e=14 rXS r=1 rXN r=1 rXT r=1 rX3 r=1 rXE r=1 |main:XS=answer rxs 1031;XN=LTCPQ,rxn;XT=rxt nocomma;X3=rx3 three;XE=;LS=answer rls 1031;CP=rCP cap [DE];|read=', 'Pg_Confirm_M_1031');
    end;

    [Test]
    procedure RoleCenterPage_Open_CaptionClassByWay_Lang1033()
    begin
        OpenRoleC('V', 1033);
        Check('OBS|open=[pxs@1033][pxn@1033][pxe@1033][pls@1033] runs=pXS e=26 pXN e=26 pXT e=26 pX3 e=26 pXE e=26 |lines:XS=answer pxs 1033;XN=LTCPQ,pxn;XT=pxt nocomma;X3=px3 three;XE=;LS=answer pls 1033;CP=pCP cap;|fact:XS=answer pxs 1033;XN=LTCPQ,pxn;XT=pxt nocomma;X3=px3 three;XE=;LS=answer pls 1033;CP=pCP cap;|read=', 'Pg_RoleC_V_1033');
        OpenRoleC('E', 1033);
        Check('OBS|open=[pxs@1033][pxn@1033][pxe@1033][pls@1033] runs=pXS e=26 pXN e=26 pXT e=26 pX3 e=26 pXE e=26 |lines:XS=answer pxs 1033;XN=LTCPQ,pxn;XT=pxt nocomma;X3=px3 three;XE=;LS=answer pls 1033;CP=pCP cap;|fact:XS=answer pxs 1033;XN=LTCPQ,pxn;XT=pxt nocomma;X3=px3 three;XE=;LS=answer pls 1033;CP=pCP cap;|read=', 'Pg_RoleC_E_1033');
    end;

    [Test]
    procedure RoleCenterPage_Open_CaptionClassByWay_Lang1031()
    begin
        OpenRoleC('V', 1031);
        Check('OBS|open=[pxs@1031][pxn@1031][pxe@1031][pls@1031] runs=pXS e=26 pXN e=26 pXT e=26 pX3 e=26 pXE e=26 |lines:XS=answer pxs 1031;XN=LTCPQ,pxn;XT=pxt nocomma;X3=px3 three;XE=;LS=answer pls 1031;CP=pCP cap [DE];|fact:XS=answer pxs 1031;XN=LTCPQ,pxn;XT=pxt nocomma;X3=px3 three;XE=;LS=answer pls 1031;CP=pCP cap [DE];|read=', 'Pg_RoleC_V_1031');
        OpenRoleC('E', 1031);
        Check('OBS|open=[pxs@1031][pxn@1031][pxe@1031][pls@1031] runs=pXS e=26 pXN e=26 pXT e=26 pX3 e=26 pXE e=26 |lines:XS=answer pxs 1031;XN=LTCPQ,pxn;XT=pxt nocomma;X3=px3 three;XE=;LS=answer pls 1031;CP=pCP cap [DE];|fact:XS=answer pxs 1031;XN=LTCPQ,pxn;XT=pxt nocomma;X3=px3 three;XE=;LS=answer pls 1031;CP=pCP cap [DE];|read=', 'Pg_RoleC_E_1031');
    end;

    [Test]
    [HandlerFunctions('RdStdDialogH')]
    procedure StandardDialogPage_Open_CaptionClassByWay_EmptyTable()
    begin
        EmptyTable := true;
        OpenStdDialog('V', 1033);
        Check('OBS|open=[rxs@1033][rxn@1033][rxe@1033][rls@1033] runs=rXS e=14 rXN e=14 rXT e=14 rX3 e=14 rXE e=14 |main:XS=answer rxs 1033;XN=LTCPQ,rxn;XT=rxt nocomma;X3=rx3 three;XE=;LS=answer rls 1033;CP=rCP cap;|read=', 'Pg_StdDialog_V_1033_Empty');
        OpenStdDialog('E', 1033);
        Check('OBS|open=[rxs@1033][rxn@1033][rxe@1033][rls@1033] runs=rXS e=14 rXN e=14 rXT e=14 rX3 e=14 rXE e=14 |main:XS=answer rxs 1033;XN=LTCPQ,rxn;XT=rxt nocomma;X3=rx3 three;XE=;LS=answer rls 1033;CP=rCP cap;|read=', 'Pg_StdDialog_E_1033_Empty');
        OpenStdDialog('N', 1033);
        Check('OBS|open=[rxs@1033][rxn@1033][rxe@1033][rls@1033] runs=rXS e=14 rXN e=14 rXT e=14 rX3 e=14 rXE e=14 |main:XS=answer rxs 1033;XN=LTCPQ,rxn;XT=rxt nocomma;X3=rx3 three;XE=;LS=answer rls 1033;CP=rCP cap;|read=', 'Pg_StdDialog_N_1033_Empty');
        OpenStdDialog('T', 1033);
        Check('OBS|open=[rxs@1033][rxn@1033][rxe@1033][rls@1033] runs=rXS e=15 rXN e=15 rXT e=15 rX3 e=15 rXE e=15 |main:XS=answer rxs 1033;XN=LTCPQ,rxn;XT=rxt nocomma;X3=rx3 three;XE=;LS=answer rls 1033;CP=rCP cap;|read=', 'Pg_StdDialog_T_1033_Empty');
        OpenStdDialog('M', 1033);
        Check('OBS|open=[rxs@1033][rxn@1033][rxe@1033][rls@1033] runs=rXS e=16 rXN e=16 rXT e=16 rX3 e=16 rXE e=16 |main:XS=answer rxs 1033;XN=LTCPQ,rxn;XT=rxt nocomma;X3=rx3 three;XE=;LS=answer rls 1033;CP=rCP cap;|read=', 'Pg_StdDialog_M_1033_Empty');
    end;

    [Test]
    [HandlerFunctions('RdNavigateH')]
    procedure NavigatePagePage_Open_CaptionClassByWay_EmptyTable()
    begin
        EmptyTable := true;
        OpenNavigate('V', 1033);
        Check('OBS|open=[rxs@1033][rxn@1033][rxe@1033][rls@1033] runs=rXS e=14 rXN e=14 rXT e=14 rX3 e=14 rXE e=14 |main:XS=answer rxs 1033;XN=LTCPQ,rxn;XT=rxt nocomma;X3=rx3 three;XE=;LS=answer rls 1033;CP=rCP cap;|read=', 'Pg_Navigate_V_1033_Empty');
        OpenNavigate('E', 1033);
        Check('OBS|open=[rxs@1033][rxn@1033][rxe@1033][rls@1033] runs=rXS e=14 rXN e=14 rXT e=14 rX3 e=14 rXE e=14 |main:XS=answer rxs 1033;XN=LTCPQ,rxn;XT=rxt nocomma;X3=rx3 three;XE=;LS=answer rls 1033;CP=rCP cap;|read=', 'Pg_Navigate_E_1033_Empty');
        OpenNavigate('N', 1033);
        Check('OBS|open=[rxs@1033][rxn@1033][rxe@1033][rls@1033] runs=rXS e=14 rXN e=14 rXT e=14 rX3 e=14 rXE e=14 |main:XS=answer rxs 1033;XN=LTCPQ,rxn;XT=rxt nocomma;X3=rx3 three;XE=;LS=answer rls 1033;CP=rCP cap;|read=', 'Pg_Navigate_N_1033_Empty');
        OpenNavigate('T', 1033);
        Check('OBS|open=[rxs@1033][rxn@1033][rxe@1033][rls@1033] runs=rXS e=15 rXN e=15 rXT e=15 rX3 e=15 rXE e=15 |main:XS=answer rxs 1033;XN=LTCPQ,rxn;XT=rxt nocomma;X3=rx3 three;XE=;LS=answer rls 1033;CP=rCP cap;|read=', 'Pg_Navigate_T_1033_Empty');
        OpenNavigate('M', 1033);
        Check('OBS|open=[rxs@1033][rxn@1033][rxe@1033][rls@1033] runs=rXS e=16 rXN e=16 rXT e=16 rX3 e=16 rXE e=16 |main:XS=answer rxs 1033;XN=LTCPQ,rxn;XT=rxt nocomma;X3=rx3 three;XE=;LS=answer rls 1033;CP=rCP cap;|read=', 'Pg_Navigate_M_1033_Empty');
    end;

    [Test]
    [HandlerFunctions('RdConfirmH')]
    procedure ConfirmationDialogPage_Open_CaptionClassByWay_EmptyTable()
    begin
        EmptyTable := true;
        OpenConfirm('M', 1033);
        Check('OBS|open=[rxs@1033][rxn@1033][rxe@1033][rls@1033] runs=rXS e=15 rXN e=15 rXT e=15 rX3 e=15 rXE e=15 |main:XS=answer rxs 1033;XN=LTCPQ,rxn;XT=rxt nocomma;X3=rx3 three;XE=;LS=answer rls 1033;CP=rCP cap;|read=', 'Pg_Confirm_M_1033_Empty');
    end;

    [Test]
    procedure RoleCenterPage_Open_CaptionClassByWay_EmptyTable()
    begin
        EmptyTable := true;
        OpenRoleC('V', 1033);
        Check('OBS|open=[pxs@1033][pxn@1033][pxe@1033][pls@1033] runs=pXS e=26 pXN e=26 pXT e=26 pX3 e=26 pXE e=26 |lines:XS=answer pxs 1033;XN=LTCPQ,pxn;XT=pxt nocomma;X3=px3 three;XE=;LS=answer pls 1033;CP=pCP cap;|fact:XS=answer pxs 1033;XN=LTCPQ,pxn;XT=pxt nocomma;X3=px3 three;XE=;LS=answer pls 1033;CP=pCP cap;|read=', 'Pg_RoleC_V_1033_Empty');
        OpenRoleC('E', 1033);
        Check('OBS|open=[pxs@1033][pxn@1033][pxe@1033][pls@1033] runs=pXS e=26 pXN e=26 pXT e=26 pX3 e=26 pXE e=26 |lines:XS=answer pxs 1033;XN=LTCPQ,pxn;XT=pxt nocomma;X3=px3 three;XE=;LS=answer pls 1033;CP=pCP cap;|fact:XS=answer pxs 1033;XN=LTCPQ,pxn;XT=pxt nocomma;X3=px3 three;XE=;LS=answer pls 1033;CP=pCP cap;|read=', 'Pg_RoleC_E_1033_Empty');
    end;

    local procedure OpenStdDialog(Way: Text; L: Integer)
    var
        P: TestPage "LT CapPg StdDialog";
        R: Record "LT CapPg Row";
    begin
        Init();
        GlobalLanguage(L);
        case Way of
            'V':
                begin
                    P.OpenView();
                    RdStdDialog(P);
                    P.Close();
                end;
            'E':
                begin
                    P.OpenEdit();
                    RdStdDialog(P);
                    P.Close();
                end;
            'N':
                begin
                    P.OpenNew();
                    RdStdDialog(P);
                    P.Close();
                end;
            'T':
                begin
                    P.Trap();
                    Page.Run(Page::"LT CapPg StdDialog");
                    RdStdDialog(P);
                    P.Close();
                end;
            'R':
                begin
                    R.FindFirst();
                    P.Trap();
                    Page.Run(Page::"LT CapPg StdDialog", R);
                    RdStdDialog(P);
                    P.Close();
                end;
            'M':
                begin
                    Page.RunModal(Page::"LT CapPg StdDialog");
                end;
        end;
        GlobalLanguage(1033);
    end;

    [ModalPageHandler]
    procedure RdStdDialogH(var P: TestPage "LT CapPg StdDialog")
    begin
        RdStdDialog(P);
    end;

    local procedure RdStdDialog(var P: TestPage "LT CapPg StdDialog")
    begin
        Out += '|open=' + Log.Take() + ' runs=' + Log.TakeRuns();
        Out += '|main:XS=' + P.XS.Caption() + ';' + 'XN=' + P.XN.Caption() + ';' + 'XT=' + P.XT.Caption() + ';' + 'X3=' + P.X3.Caption() + ';' + 'XE=' + P.XE.Caption() + ';' + 'LS=' + P.LS.Caption() + ';' + 'CP=' + P.CP.Caption() + ';';
        Out += '|read=' + Log.Take() + Log.TakeRuns();
    end;

    local procedure OpenNavigate(Way: Text; L: Integer)
    var
        P: TestPage "LT CapPg Navigate";
        R: Record "LT CapPg Row";
    begin
        Init();
        GlobalLanguage(L);
        case Way of
            'V':
                begin
                    P.OpenView();
                    RdNavigate(P);
                    P.Close();
                end;
            'E':
                begin
                    P.OpenEdit();
                    RdNavigate(P);
                    P.Close();
                end;
            'N':
                begin
                    P.OpenNew();
                    RdNavigate(P);
                    P.Close();
                end;
            'T':
                begin
                    P.Trap();
                    Page.Run(Page::"LT CapPg Navigate");
                    RdNavigate(P);
                    P.Close();
                end;
            'R':
                begin
                    R.FindFirst();
                    P.Trap();
                    Page.Run(Page::"LT CapPg Navigate", R);
                    RdNavigate(P);
                    P.Close();
                end;
            'M':
                begin
                    Page.RunModal(Page::"LT CapPg Navigate");
                end;
        end;
        GlobalLanguage(1033);
    end;

    [ModalPageHandler]
    procedure RdNavigateH(var P: TestPage "LT CapPg Navigate")
    begin
        RdNavigate(P);
    end;

    local procedure RdNavigate(var P: TestPage "LT CapPg Navigate")
    begin
        Out += '|open=' + Log.Take() + ' runs=' + Log.TakeRuns();
        Out += '|main:XS=' + P.XS.Caption() + ';' + 'XN=' + P.XN.Caption() + ';' + 'XT=' + P.XT.Caption() + ';' + 'X3=' + P.X3.Caption() + ';' + 'XE=' + P.XE.Caption() + ';' + 'LS=' + P.LS.Caption() + ';' + 'CP=' + P.CP.Caption() + ';';
        Out += '|read=' + Log.Take() + Log.TakeRuns();
    end;

    local procedure OpenConfirm(Way: Text; L: Integer)
    var
        P: TestPage "LT CapPg Confirm";
    begin
        Init();
        GlobalLanguage(L);
        case Way of
            'M':
                begin
                    Page.RunModal(Page::"LT CapPg Confirm");
                end;
        end;
        GlobalLanguage(1033);
    end;

    [ModalPageHandler]
    procedure RdConfirmH(var P: TestPage "LT CapPg Confirm")
    begin
        RdConfirm(P);
    end;

    local procedure RdConfirm(var P: TestPage "LT CapPg Confirm")
    begin
        Out += '|open=' + Log.Take() + ' runs=' + Log.TakeRuns();
        Out += '|main:XS=' + P.XS.Caption() + ';' + 'XN=' + P.XN.Caption() + ';' + 'XT=' + P.XT.Caption() + ';' + 'X3=' + P.X3.Caption() + ';' + 'XE=' + P.XE.Caption() + ';' + 'LS=' + P.LS.Caption() + ';' + 'CP=' + P.CP.Caption() + ';';
        Out += '|read=' + Log.Take() + Log.TakeRuns();
    end;

    local procedure OpenRoleC(Way: Text; L: Integer)
    var
        P: TestPage "LT CapPg RoleC";
    begin
        Init();
        GlobalLanguage(L);
        case Way of
            'V':
                begin
                    P.OpenView();
                    RdRoleC(P);
                    P.Close();
                end;
            'E':
                begin
                    P.OpenEdit();
                    RdRoleC(P);
                    P.Close();
                end;
        end;
        GlobalLanguage(1033);
    end;

    local procedure RdRoleC(var P: TestPage "LT CapPg RoleC")
    begin
        Out += '|open=' + Log.Take() + ' runs=' + Log.TakeRuns();
        Out += '|lines:XS=' + P.Lines.XS.Caption() + ';' + 'XN=' + P.Lines.XN.Caption() + ';' + 'XT=' + P.Lines.XT.Caption() + ';' + 'X3=' + P.Lines.X3.Caption() + ';' + 'XE=' + P.Lines.XE.Caption() + ';' + 'LS=' + P.Lines.LS.Caption() + ';' + 'CP=' + P.Lines.CP.Caption() + ';';
        Out += '|fact:XS=' + P.Fact.XS.Caption() + ';' + 'XN=' + P.Fact.XN.Caption() + ';' + 'XT=' + P.Fact.XT.Caption() + ';' + 'X3=' + P.Fact.X3.Caption() + ';' + 'XE=' + P.Fact.XE.Caption() + ';' + 'LS=' + P.Fact.LS.Caption() + ';' + 'CP=' + P.Fact.CP.Caption() + ';';
        Out += '|read=' + Log.Take() + Log.TakeRuns();
    end;

    local procedure Init()
    var
        R: Record "LT CapPg Row";
        L: Record "LT CapPg Line";
    begin
        GlobalLanguage(1033);
        R.DeleteAll();
        R."No." := 'A';
        if not EmptyTable then
            R.Insert();
        L.DeleteAll();
        L."No." := 'A';
        if not EmptyTable then
            L.Insert();
        Commit();
        SelectLatestVersion();
        Log.Take();
        Log.TakeRuns();
        Out := 'OBS';
    end;

    local procedure Check(Expected: Text; Cell: Text)
    var
        Assert: Codeunit Assert;
    begin
        GlobalLanguage(1033);
        Assert.AreEqual(Expected, DelChr(Out, '>', ' '), Cell);
    end;
}
