// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-captionclass-property
// Scope: in-scope
// Fixtures used: own pages of LtCapPgPages.al, log 97721, resolver 97722; translation units in the de-DE file
// CaptionClass of fields at the open of a page, by PageType (List, Document, Worksheet, ListPlus) and way of opening
// Each assert names its cell: Pg_<page>_<way>_<language>; V OpenView, E OpenEdit, N OpenNew, T Page.Run, R Page.Run with a
// record, M Page.RunModal. open = resolver events of the open (each listed once), runs = expression runs of the open (e with a
// blank record, r with the row), main / lines / fact = field captions per page part, read = events and runs of those reads.
// Probe: written against real BC 28.5 (al-runner issue 11286).
// The *_EmptyTable tests are the same cells over a source table with no row.
// BC versions: 27.0+

codeunit 97725 "LT CapPg List Open"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Log: Codeunit "LT CapPg Log";
        Out: Text;
        EmptyTable: Boolean;

    [Test]
    [HandlerFunctions('RdListH')]
    procedure ListPage_Open_CaptionClassByWay_Lang1033()
    begin
        OpenList('V', 1033);
        Check('OBS|open=[rxs@1033][rxn@1033][rxe@1033][rls@1033][pxs@1033][pxn@1033][pxe@1033][pls@1033] runs=rXS e=12 rXN e=12 rXT e=12 rX3 e=12 rXE e=12 pXS e=12 pXN e=12 pXT e=12 pX3 e=12 pXE e=12 rXS r=1 rXN r=1 rXT r=1 rX3 r=1 rXE r=1 pXS r=1 pXN r=1 pXT r=1 pX3 r=1 pXE r=1 |main:XS=answer rxs 1033;XN=LTCPQ,rxn;XT=rxt nocomma;X3=rx3 three;XE=;LS=answer rls 1033;CP=rCP cap;|fact:XS=answer pxs 1033;XN=LTCPQ,pxn;XT=pxt nocomma;X3=px3 three;XE=;LS=answer pls 1033;CP=pCP cap;|read=', 'Pg_List_V_1033');
        OpenList('E', 1033);
        Check('OBS|open=[rxs@1033][rxn@1033][rxe@1033][rls@1033][pxs@1033][pxn@1033][pxe@1033][pls@1033] runs=rXS e=12 rXN e=12 rXT e=12 rX3 e=12 rXE e=12 pXS e=12 pXN e=12 pXT e=12 pX3 e=12 pXE e=12 rXS r=1 rXN r=1 rXT r=1 rX3 r=1 rXE r=1 pXS r=1 pXN r=1 pXT r=1 pX3 r=1 pXE r=1 |main:XS=answer rxs 1033;XN=LTCPQ,rxn;XT=rxt nocomma;X3=rx3 three;XE=;LS=answer rls 1033;CP=rCP cap;|fact:XS=answer pxs 1033;XN=LTCPQ,pxn;XT=pxt nocomma;X3=px3 three;XE=;LS=answer pls 1033;CP=pCP cap;|read=', 'Pg_List_E_1033');
        OpenList('N', 1033);
        Check('OBS|open=[rxs@1033][rxn@1033][rxe@1033][rls@1033][pxs@1033][pxn@1033][pxe@1033][pls@1033] runs=rXS e=13 rXN e=13 rXT e=13 rX3 e=13 rXE e=13 pXS e=14 pXN e=14 pXT e=14 pX3 e=14 pXE e=14 |main:XS=answer rxs 1033;XN=LTCPQ,rxn;XT=rxt nocomma;X3=rx3 three;XE=;LS=answer rls 1033;CP=rCP cap;|fact:XS=answer pxs 1033;XN=LTCPQ,pxn;XT=pxt nocomma;X3=px3 three;XE=;LS=answer pls 1033;CP=pCP cap;|read=', 'Pg_List_N_1033');
        OpenList('T', 1033);
        Check('OBS|open=[rxs@1033][rxn@1033][rxe@1033][rls@1033][pxs@1033][pxn@1033][pxe@1033][pls@1033] runs=rXS e=13 rXN e=13 rXT e=13 rX3 e=13 rXE e=13 pXS e=12 pXN e=12 pXT e=12 pX3 e=12 pXE e=12 rXS r=1 rXN r=1 rXT r=1 rX3 r=1 rXE r=1 pXS r=1 pXN r=1 pXT r=1 pX3 r=1 pXE r=1 |main:XS=answer rxs 1033;XN=LTCPQ,rxn;XT=rxt nocomma;X3=rx3 three;XE=;LS=answer rls 1033;CP=rCP cap;|fact:XS=answer pxs 1033;XN=LTCPQ,pxn;XT=pxt nocomma;X3=px3 three;XE=;LS=answer pls 1033;CP=pCP cap;|read=', 'Pg_List_T_1033');
        OpenList('R', 1033);
        Check('OBS|open=[rxs@1033][rxn@1033][rxe@1033][rls@1033][pxs@1033][pxn@1033][pxe@1033][pls@1033] runs=rXS e=12 rXN e=12 rXT e=12 rX3 e=12 rXE e=12 rXS r=2 rXN r=2 rXT r=2 rX3 r=2 rXE r=2 pXS e=12 pXN e=12 pXT e=12 pX3 e=12 pXE e=12 pXS r=1 pXN r=1 pXT r=1 pX3 r=1 pXE r=1 |main:XS=answer rxs 1033;XN=LTCPQ,rxn;XT=rxt nocomma;X3=rx3 three;XE=;LS=answer rls 1033;CP=rCP cap;|fact:XS=answer pxs 1033;XN=LTCPQ,pxn;XT=pxt nocomma;X3=px3 three;XE=;LS=answer pls 1033;CP=pCP cap;|read=', 'Pg_List_R_1033');
        OpenList('M', 1033);
        Check('OBS|open=[rxs@1033][rxn@1033][rxe@1033][rls@1033][pxs@1033][pxn@1033][pxe@1033][pls@1033] runs=rXS e=13 rXN e=13 rXT e=13 rX3 e=13 rXE e=13 pXS e=12 pXN e=12 pXT e=12 pX3 e=12 pXE e=12 rXS r=1 rXN r=1 rXT r=1 rX3 r=1 rXE r=1 pXS r=1 pXN r=1 pXT r=1 pX3 r=1 pXE r=1 |main:XS=answer rxs 1033;XN=LTCPQ,rxn;XT=rxt nocomma;X3=rx3 three;XE=;LS=answer rls 1033;CP=rCP cap;|fact:XS=answer pxs 1033;XN=LTCPQ,pxn;XT=pxt nocomma;X3=px3 three;XE=;LS=answer pls 1033;CP=pCP cap;|read=', 'Pg_List_M_1033');
    end;

    [Test]
    [HandlerFunctions('RdListH')]
    procedure ListPage_Open_CaptionClassByWay_Lang1031()
    begin
        OpenList('V', 1031);
        Check('OBS|open=[rxs@1031][rxn@1031][rxe@1031][rls@1031][pxs@1031][pxn@1031][pxe@1031][pls@1031] runs=rXS e=12 rXN e=12 rXT e=12 rX3 e=12 rXE e=12 pXS e=12 pXN e=12 pXT e=12 pX3 e=12 pXE e=12 rXS r=1 rXN r=1 rXT r=1 rX3 r=1 rXE r=1 pXS r=1 pXN r=1 pXT r=1 pX3 r=1 pXE r=1 |main:XS=answer rxs 1031;XN=LTCPQ,rxn;XT=rxt nocomma;X3=rx3 three;XE=;LS=answer rls 1031;CP=rCP cap [DE];|fact:XS=answer pxs 1031;XN=LTCPQ,pxn;XT=pxt nocomma;X3=px3 three;XE=;LS=answer pls 1031;CP=pCP cap [DE];|read=', 'Pg_List_V_1031');
        OpenList('E', 1031);
        Check('OBS|open=[rxs@1031][rxn@1031][rxe@1031][rls@1031][pxs@1031][pxn@1031][pxe@1031][pls@1031] runs=rXS e=12 rXN e=12 rXT e=12 rX3 e=12 rXE e=12 pXS e=12 pXN e=12 pXT e=12 pX3 e=12 pXE e=12 rXS r=1 rXN r=1 rXT r=1 rX3 r=1 rXE r=1 pXS r=1 pXN r=1 pXT r=1 pX3 r=1 pXE r=1 |main:XS=answer rxs 1031;XN=LTCPQ,rxn;XT=rxt nocomma;X3=rx3 three;XE=;LS=answer rls 1031;CP=rCP cap [DE];|fact:XS=answer pxs 1031;XN=LTCPQ,pxn;XT=pxt nocomma;X3=px3 three;XE=;LS=answer pls 1031;CP=pCP cap [DE];|read=', 'Pg_List_E_1031');
        OpenList('N', 1031);
        Check('OBS|open=[rxs@1031][rxn@1031][rxe@1031][rls@1031][pxs@1031][pxn@1031][pxe@1031][pls@1031] runs=rXS e=13 rXN e=13 rXT e=13 rX3 e=13 rXE e=13 pXS e=14 pXN e=14 pXT e=14 pX3 e=14 pXE e=14 |main:XS=answer rxs 1031;XN=LTCPQ,rxn;XT=rxt nocomma;X3=rx3 three;XE=;LS=answer rls 1031;CP=rCP cap [DE];|fact:XS=answer pxs 1031;XN=LTCPQ,pxn;XT=pxt nocomma;X3=px3 three;XE=;LS=answer pls 1031;CP=pCP cap [DE];|read=', 'Pg_List_N_1031');
        OpenList('T', 1031);
        Check('OBS|open=[rxs@1031][rxn@1031][rxe@1031][rls@1031][pxs@1031][pxn@1031][pxe@1031][pls@1031] runs=rXS e=13 rXN e=13 rXT e=13 rX3 e=13 rXE e=13 pXS e=12 pXN e=12 pXT e=12 pX3 e=12 pXE e=12 rXS r=1 rXN r=1 rXT r=1 rX3 r=1 rXE r=1 pXS r=1 pXN r=1 pXT r=1 pX3 r=1 pXE r=1 |main:XS=answer rxs 1031;XN=LTCPQ,rxn;XT=rxt nocomma;X3=rx3 three;XE=;LS=answer rls 1031;CP=rCP cap [DE];|fact:XS=answer pxs 1031;XN=LTCPQ,pxn;XT=pxt nocomma;X3=px3 three;XE=;LS=answer pls 1031;CP=pCP cap [DE];|read=', 'Pg_List_T_1031');
        OpenList('R', 1031);
        Check('OBS|open=[rxs@1031][rxn@1031][rxe@1031][rls@1031][pxs@1031][pxn@1031][pxe@1031][pls@1031] runs=rXS e=12 rXN e=12 rXT e=12 rX3 e=12 rXE e=12 rXS r=2 rXN r=2 rXT r=2 rX3 r=2 rXE r=2 pXS e=12 pXN e=12 pXT e=12 pX3 e=12 pXE e=12 pXS r=1 pXN r=1 pXT r=1 pX3 r=1 pXE r=1 |main:XS=answer rxs 1031;XN=LTCPQ,rxn;XT=rxt nocomma;X3=rx3 three;XE=;LS=answer rls 1031;CP=rCP cap [DE];|fact:XS=answer pxs 1031;XN=LTCPQ,pxn;XT=pxt nocomma;X3=px3 three;XE=;LS=answer pls 1031;CP=pCP cap [DE];|read=', 'Pg_List_R_1031');
        OpenList('M', 1031);
        Check('OBS|open=[rxs@1031][rxn@1031][rxe@1031][rls@1031][pxs@1031][pxn@1031][pxe@1031][pls@1031] runs=rXS e=13 rXN e=13 rXT e=13 rX3 e=13 rXE e=13 pXS e=12 pXN e=12 pXT e=12 pX3 e=12 pXE e=12 rXS r=1 rXN r=1 rXT r=1 rX3 r=1 rXE r=1 pXS r=1 pXN r=1 pXT r=1 pX3 r=1 pXE r=1 |main:XS=answer rxs 1031;XN=LTCPQ,rxn;XT=rxt nocomma;X3=rx3 three;XE=;LS=answer rls 1031;CP=rCP cap [DE];|fact:XS=answer pxs 1031;XN=LTCPQ,pxn;XT=pxt nocomma;X3=px3 three;XE=;LS=answer pls 1031;CP=pCP cap [DE];|read=', 'Pg_List_M_1031');
    end;

    [Test]
    [HandlerFunctions('RdDocumentH')]
    procedure DocumentPage_Open_CaptionClassByWay_Lang1033()
    begin
        OpenDocument('V', 1033);
        Check('OBS|open=[rxs@1033][rxn@1033][rxe@1033][rls@1033][pxs@1033][pxn@1033][pxe@1033][pls@1033] runs=rXS e=13 rXN e=13 rXT e=13 rX3 e=13 rXE e=13 pXS e=25 pXN e=25 pXT e=25 pX3 e=25 pXE e=25 rXS r=1 rXN r=1 rXT r=1 rX3 r=1 rXE r=1 pXS r=2 pXN r=2 pXT r=2 pX3 r=2 pXE r=2 |main:XS=answer rxs 1033;XN=LTCPQ,rxn;XT=rxt nocomma;X3=rx3 three;XE=;LS=answer rls 1033;CP=rCP cap;|lines:XS=answer pxs 1033;XN=LTCPQ,pxn;XT=pxt nocomma;X3=px3 three;XE=;LS=answer pls 1033;CP=pCP cap;|fact:XS=answer pxs 1033;XN=LTCPQ,pxn;XT=pxt nocomma;X3=px3 three;XE=;LS=answer pls 1033;CP=pCP cap;|read=', 'Pg_Document_V_1033');
        OpenDocument('E', 1033);
        Check('OBS|open=[rxs@1033][rxn@1033][rxe@1033][rls@1033][pxs@1033][pxn@1033][pxe@1033][pls@1033] runs=rXS e=13 rXN e=13 rXT e=13 rX3 e=13 rXE e=13 pXS e=25 pXN e=25 pXT e=25 pX3 e=25 pXE e=25 rXS r=1 rXN r=1 rXT r=1 rX3 r=1 rXE r=1 pXS r=2 pXN r=2 pXT r=2 pX3 r=2 pXE r=2 |main:XS=answer rxs 1033;XN=LTCPQ,rxn;XT=rxt nocomma;X3=rx3 three;XE=;LS=answer rls 1033;CP=rCP cap;|lines:XS=answer pxs 1033;XN=LTCPQ,pxn;XT=pxt nocomma;X3=px3 three;XE=;LS=answer pls 1033;CP=pCP cap;|fact:XS=answer pxs 1033;XN=LTCPQ,pxn;XT=pxt nocomma;X3=px3 three;XE=;LS=answer pls 1033;CP=pCP cap;|read=', 'Pg_Document_E_1033');
        OpenDocument('N', 1033);
        Check('OBS|open=[rxs@1033][rxn@1033][rxe@1033][rls@1033][pxs@1033][pxn@1033][pxe@1033][pls@1033] runs=rXS e=14 rXN e=14 rXT e=14 rX3 e=14 rXE e=14 pXS e=31 pXN e=31 pXT e=31 pX3 e=31 pXE e=31 |main:XS=answer rxs 1033;XN=LTCPQ,rxn;XT=rxt nocomma;X3=rx3 three;XE=;LS=answer rls 1033;CP=rCP cap;|lines:XS=answer pxs 1033;XN=LTCPQ,pxn;XT=pxt nocomma;X3=px3 three;XE=;LS=answer pls 1033;CP=pCP cap;|fact:XS=answer pxs 1033;XN=LTCPQ,pxn;XT=pxt nocomma;X3=px3 three;XE=;LS=answer pls 1033;CP=pCP cap;|read=rXS e=2 rXN e=2 rXT e=2 rX3 e=2 rXE e=2 pXS e=6 pXN e=6 pXT e=6 pX3 e=6 pXE e=6', 'Pg_Document_N_1033');
        OpenDocument('T', 1033);
        Check('OBS|open=[rxs@1033][rxn@1033][rxe@1033][rls@1033][pxs@1033][pxn@1033][pxe@1033][pls@1033] runs=rXS e=14 rXN e=14 rXT e=14 rX3 e=14 rXE e=14 pXS e=25 pXN e=25 pXT e=25 pX3 e=25 pXE e=25 rXS r=1 rXN r=1 rXT r=1 rX3 r=1 rXE r=1 pXS r=2 pXN r=2 pXT r=2 pX3 r=2 pXE r=2 |main:XS=answer rxs 1033;XN=LTCPQ,rxn;XT=rxt nocomma;X3=rx3 three;XE=;LS=answer rls 1033;CP=rCP cap;|lines:XS=answer pxs 1033;XN=LTCPQ,pxn;XT=pxt nocomma;X3=px3 three;XE=;LS=answer pls 1033;CP=pCP cap;|fact:XS=answer pxs 1033;XN=LTCPQ,pxn;XT=pxt nocomma;X3=px3 three;XE=;LS=answer pls 1033;CP=pCP cap;|read=', 'Pg_Document_T_1033');
        OpenDocument('R', 1033);
        Check('OBS|open=[rxs@1033][rxn@1033][rxe@1033][rls@1033][pxs@1033][pxn@1033][pxe@1033][pls@1033] runs=rXS e=13 rXN e=13 rXT e=13 rX3 e=13 rXE e=13 rXS r=2 rXN r=2 rXT r=2 rX3 r=2 rXE r=2 pXS e=25 pXN e=25 pXT e=25 pX3 e=25 pXE e=25 pXS r=2 pXN r=2 pXT r=2 pX3 r=2 pXE r=2 |main:XS=answer rxs 1033;XN=LTCPQ,rxn;XT=rxt nocomma;X3=rx3 three;XE=;LS=answer rls 1033;CP=rCP cap;|lines:XS=answer pxs 1033;XN=LTCPQ,pxn;XT=pxt nocomma;X3=px3 three;XE=;LS=answer pls 1033;CP=pCP cap;|fact:XS=answer pxs 1033;XN=LTCPQ,pxn;XT=pxt nocomma;X3=px3 three;XE=;LS=answer pls 1033;CP=pCP cap;|read=', 'Pg_Document_R_1033');
        OpenDocument('M', 1033);
        Check('OBS|open=[rxs@1033][rxn@1033][rxe@1033][rls@1033][pxs@1033][pxn@1033][pxe@1033][pls@1033] runs=rXS e=15 rXN e=15 rXT e=15 rX3 e=15 rXE e=15 pXS e=25 pXN e=25 pXT e=25 pX3 e=25 pXE e=25 rXS r=1 rXN r=1 rXT r=1 rX3 r=1 rXE r=1 pXS r=2 pXN r=2 pXT r=2 pX3 r=2 pXE r=2 |main:XS=answer rxs 1033;XN=LTCPQ,rxn;XT=rxt nocomma;X3=rx3 three;XE=;LS=answer rls 1033;CP=rCP cap;|lines:XS=answer pxs 1033;XN=LTCPQ,pxn;XT=pxt nocomma;X3=px3 three;XE=;LS=answer pls 1033;CP=pCP cap;|fact:XS=answer pxs 1033;XN=LTCPQ,pxn;XT=pxt nocomma;X3=px3 three;XE=;LS=answer pls 1033;CP=pCP cap;|read=', 'Pg_Document_M_1033');
    end;

    [Test]
    [HandlerFunctions('RdDocumentH')]
    procedure DocumentPage_Open_CaptionClassByWay_Lang1031()
    begin
        OpenDocument('V', 1031);
        Check('OBS|open=[rxs@1031][rxn@1031][rxe@1031][rls@1031][pxs@1031][pxn@1031][pxe@1031][pls@1031] runs=rXS e=13 rXN e=13 rXT e=13 rX3 e=13 rXE e=13 pXS e=25 pXN e=25 pXT e=25 pX3 e=25 pXE e=25 rXS r=1 rXN r=1 rXT r=1 rX3 r=1 rXE r=1 pXS r=2 pXN r=2 pXT r=2 pX3 r=2 pXE r=2 |main:XS=answer rxs 1031;XN=LTCPQ,rxn;XT=rxt nocomma;X3=rx3 three;XE=;LS=answer rls 1031;CP=rCP cap [DE];|lines:XS=answer pxs 1031;XN=LTCPQ,pxn;XT=pxt nocomma;X3=px3 three;XE=;LS=answer pls 1031;CP=pCP cap [DE];|fact:XS=answer pxs 1031;XN=LTCPQ,pxn;XT=pxt nocomma;X3=px3 three;XE=;LS=answer pls 1031;CP=pCP cap [DE];|read=', 'Pg_Document_V_1031');
        OpenDocument('E', 1031);
        Check('OBS|open=[rxs@1031][rxn@1031][rxe@1031][rls@1031][pxs@1031][pxn@1031][pxe@1031][pls@1031] runs=rXS e=13 rXN e=13 rXT e=13 rX3 e=13 rXE e=13 pXS e=25 pXN e=25 pXT e=25 pX3 e=25 pXE e=25 rXS r=1 rXN r=1 rXT r=1 rX3 r=1 rXE r=1 pXS r=2 pXN r=2 pXT r=2 pX3 r=2 pXE r=2 |main:XS=answer rxs 1031;XN=LTCPQ,rxn;XT=rxt nocomma;X3=rx3 three;XE=;LS=answer rls 1031;CP=rCP cap [DE];|lines:XS=answer pxs 1031;XN=LTCPQ,pxn;XT=pxt nocomma;X3=px3 three;XE=;LS=answer pls 1031;CP=pCP cap [DE];|fact:XS=answer pxs 1031;XN=LTCPQ,pxn;XT=pxt nocomma;X3=px3 three;XE=;LS=answer pls 1031;CP=pCP cap [DE];|read=', 'Pg_Document_E_1031');
        OpenDocument('N', 1031);
        Check('OBS|open=[rxs@1031][rxn@1031][rxe@1031][rls@1031][pxs@1031][pxn@1031][pxe@1031][pls@1031] runs=rXS e=14 rXN e=14 rXT e=14 rX3 e=14 rXE e=14 pXS e=31 pXN e=31 pXT e=31 pX3 e=31 pXE e=31 |main:XS=answer rxs 1031;XN=LTCPQ,rxn;XT=rxt nocomma;X3=rx3 three;XE=;LS=answer rls 1031;CP=rCP cap [DE];|lines:XS=answer pxs 1031;XN=LTCPQ,pxn;XT=pxt nocomma;X3=px3 three;XE=;LS=answer pls 1031;CP=pCP cap [DE];|fact:XS=answer pxs 1031;XN=LTCPQ,pxn;XT=pxt nocomma;X3=px3 three;XE=;LS=answer pls 1031;CP=pCP cap [DE];|read=rXS e=2 rXN e=2 rXT e=2 rX3 e=2 rXE e=2 pXS e=6 pXN e=6 pXT e=6 pX3 e=6 pXE e=6', 'Pg_Document_N_1031');
        OpenDocument('T', 1031);
        Check('OBS|open=[rxs@1031][rxn@1031][rxe@1031][rls@1031][pxs@1031][pxn@1031][pxe@1031][pls@1031] runs=rXS e=14 rXN e=14 rXT e=14 rX3 e=14 rXE e=14 pXS e=25 pXN e=25 pXT e=25 pX3 e=25 pXE e=25 rXS r=1 rXN r=1 rXT r=1 rX3 r=1 rXE r=1 pXS r=2 pXN r=2 pXT r=2 pX3 r=2 pXE r=2 |main:XS=answer rxs 1031;XN=LTCPQ,rxn;XT=rxt nocomma;X3=rx3 three;XE=;LS=answer rls 1031;CP=rCP cap [DE];|lines:XS=answer pxs 1031;XN=LTCPQ,pxn;XT=pxt nocomma;X3=px3 three;XE=;LS=answer pls 1031;CP=pCP cap [DE];|fact:XS=answer pxs 1031;XN=LTCPQ,pxn;XT=pxt nocomma;X3=px3 three;XE=;LS=answer pls 1031;CP=pCP cap [DE];|read=', 'Pg_Document_T_1031');
        OpenDocument('R', 1031);
        Check('OBS|open=[rxs@1031][rxn@1031][rxe@1031][rls@1031][pxs@1031][pxn@1031][pxe@1031][pls@1031] runs=rXS e=13 rXN e=13 rXT e=13 rX3 e=13 rXE e=13 rXS r=2 rXN r=2 rXT r=2 rX3 r=2 rXE r=2 pXS e=25 pXN e=25 pXT e=25 pX3 e=25 pXE e=25 pXS r=2 pXN r=2 pXT r=2 pX3 r=2 pXE r=2 |main:XS=answer rxs 1031;XN=LTCPQ,rxn;XT=rxt nocomma;X3=rx3 three;XE=;LS=answer rls 1031;CP=rCP cap [DE];|lines:XS=answer pxs 1031;XN=LTCPQ,pxn;XT=pxt nocomma;X3=px3 three;XE=;LS=answer pls 1031;CP=pCP cap [DE];|fact:XS=answer pxs 1031;XN=LTCPQ,pxn;XT=pxt nocomma;X3=px3 three;XE=;LS=answer pls 1031;CP=pCP cap [DE];|read=', 'Pg_Document_R_1031');
        OpenDocument('M', 1031);
        Check('OBS|open=[rxs@1031][rxn@1031][rxe@1031][rls@1031][pxs@1031][pxn@1031][pxe@1031][pls@1031] runs=rXS e=15 rXN e=15 rXT e=15 rX3 e=15 rXE e=15 pXS e=25 pXN e=25 pXT e=25 pX3 e=25 pXE e=25 rXS r=1 rXN r=1 rXT r=1 rX3 r=1 rXE r=1 pXS r=2 pXN r=2 pXT r=2 pX3 r=2 pXE r=2 |main:XS=answer rxs 1031;XN=LTCPQ,rxn;XT=rxt nocomma;X3=rx3 three;XE=;LS=answer rls 1031;CP=rCP cap [DE];|lines:XS=answer pxs 1031;XN=LTCPQ,pxn;XT=pxt nocomma;X3=px3 three;XE=;LS=answer pls 1031;CP=pCP cap [DE];|fact:XS=answer pxs 1031;XN=LTCPQ,pxn;XT=pxt nocomma;X3=px3 three;XE=;LS=answer pls 1031;CP=pCP cap [DE];|read=', 'Pg_Document_M_1031');
    end;

    [Test]
    [HandlerFunctions('RdWorksheetH')]
    procedure WorksheetPage_Open_CaptionClassByWay_Lang1033()
    begin
        OpenWorksheet('V', 1033);
        Check('OBS|open=[rxs@1033][rxn@1033][rxe@1033][rls@1033] runs=rXS e=12 rXN e=12 rXT e=12 rX3 e=12 rXE e=12 rXS r=1 rXN r=1 rXT r=1 rX3 r=1 rXE r=1 |main:XS=answer rxs 1033;XN=LTCPQ,rxn;XT=rxt nocomma;X3=rx3 three;XE=;LS=answer rls 1033;CP=rCP cap;|read=', 'Pg_Worksheet_V_1033');
        OpenWorksheet('E', 1033);
        Check('OBS|open=[rxs@1033][rxn@1033][rxe@1033][rls@1033] runs=rXS e=12 rXN e=12 rXT e=12 rX3 e=12 rXE e=12 rXS r=1 rXN r=1 rXT r=1 rX3 r=1 rXE r=1 |main:XS=answer rxs 1033;XN=LTCPQ,rxn;XT=rxt nocomma;X3=rx3 three;XE=;LS=answer rls 1033;CP=rCP cap;|read=', 'Pg_Worksheet_E_1033');
        OpenWorksheet('T', 1033);
        Check('OBS|open=[rxs@1033][rxn@1033][rxe@1033][rls@1033] runs=rXS e=13 rXN e=13 rXT e=13 rX3 e=13 rXE e=13 rXS r=1 rXN r=1 rXT r=1 rX3 r=1 rXE r=1 |main:XS=answer rxs 1033;XN=LTCPQ,rxn;XT=rxt nocomma;X3=rx3 three;XE=;LS=answer rls 1033;CP=rCP cap;|read=', 'Pg_Worksheet_T_1033');
        OpenWorksheet('R', 1033);
        Check('OBS|open=[rxs@1033][rxn@1033][rxe@1033][rls@1033] runs=rXS e=12 rXN e=12 rXT e=12 rX3 e=12 rXE e=12 rXS r=2 rXN r=2 rXT r=2 rX3 r=2 rXE r=2 |main:XS=answer rxs 1033;XN=LTCPQ,rxn;XT=rxt nocomma;X3=rx3 three;XE=;LS=answer rls 1033;CP=rCP cap;|read=', 'Pg_Worksheet_R_1033');
        OpenWorksheet('M', 1033);
        Check('OBS|open=[rxs@1033][rxn@1033][rxe@1033][rls@1033] runs=rXS e=13 rXN e=13 rXT e=13 rX3 e=13 rXE e=13 rXS r=1 rXN r=1 rXT r=1 rX3 r=1 rXE r=1 |main:XS=answer rxs 1033;XN=LTCPQ,rxn;XT=rxt nocomma;X3=rx3 three;XE=;LS=answer rls 1033;CP=rCP cap;|read=', 'Pg_Worksheet_M_1033');
    end;

    [Test]
    procedure WorksheetPage_OpenNew_Refused_Lang1033()
    begin
        Init();
        GlobalLanguage(1033);
        asserterror OpenNewOfWorksheet();
        Out := GetLastErrorText();
        Check('The view mode ''Create'' is not supported by the page ID ''97726''.', 'Pg_Worksheet_N_1033');
    end;

    [Test]
    [HandlerFunctions('RdWorksheetH')]
    procedure WorksheetPage_Open_CaptionClassByWay_Lang1031()
    begin
        OpenWorksheet('V', 1031);
        Check('OBS|open=[rxs@1031][rxn@1031][rxe@1031][rls@1031] runs=rXS e=12 rXN e=12 rXT e=12 rX3 e=12 rXE e=12 rXS r=1 rXN r=1 rXT r=1 rX3 r=1 rXE r=1 |main:XS=answer rxs 1031;XN=LTCPQ,rxn;XT=rxt nocomma;X3=rx3 three;XE=;LS=answer rls 1031;CP=rCP cap [DE];|read=', 'Pg_Worksheet_V_1031');
        OpenWorksheet('E', 1031);
        Check('OBS|open=[rxs@1031][rxn@1031][rxe@1031][rls@1031] runs=rXS e=12 rXN e=12 rXT e=12 rX3 e=12 rXE e=12 rXS r=1 rXN r=1 rXT r=1 rX3 r=1 rXE r=1 |main:XS=answer rxs 1031;XN=LTCPQ,rxn;XT=rxt nocomma;X3=rx3 three;XE=;LS=answer rls 1031;CP=rCP cap [DE];|read=', 'Pg_Worksheet_E_1031');
        OpenWorksheet('T', 1031);
        Check('OBS|open=[rxs@1031][rxn@1031][rxe@1031][rls@1031] runs=rXS e=13 rXN e=13 rXT e=13 rX3 e=13 rXE e=13 rXS r=1 rXN r=1 rXT r=1 rX3 r=1 rXE r=1 |main:XS=answer rxs 1031;XN=LTCPQ,rxn;XT=rxt nocomma;X3=rx3 three;XE=;LS=answer rls 1031;CP=rCP cap [DE];|read=', 'Pg_Worksheet_T_1031');
        OpenWorksheet('R', 1031);
        Check('OBS|open=[rxs@1031][rxn@1031][rxe@1031][rls@1031] runs=rXS e=12 rXN e=12 rXT e=12 rX3 e=12 rXE e=12 rXS r=2 rXN r=2 rXT r=2 rX3 r=2 rXE r=2 |main:XS=answer rxs 1031;XN=LTCPQ,rxn;XT=rxt nocomma;X3=rx3 three;XE=;LS=answer rls 1031;CP=rCP cap [DE];|read=', 'Pg_Worksheet_R_1031');
        OpenWorksheet('M', 1031);
        Check('OBS|open=[rxs@1031][rxn@1031][rxe@1031][rls@1031] runs=rXS e=13 rXN e=13 rXT e=13 rX3 e=13 rXE e=13 rXS r=1 rXN r=1 rXT r=1 rX3 r=1 rXE r=1 |main:XS=answer rxs 1031;XN=LTCPQ,rxn;XT=rxt nocomma;X3=rx3 three;XE=;LS=answer rls 1031;CP=rCP cap [DE];|read=', 'Pg_Worksheet_M_1031');
    end;

    [Test]
    procedure WorksheetPage_OpenNew_Refused_Lang1031()
    begin
        Init();
        GlobalLanguage(1031);
        asserterror OpenNewOfWorksheet();
        Out := GetLastErrorText();
        Check('Der Ansichtsmodus ''Create'' wird von der Seiten-ID ''97726'' nicht unterstützt.', 'Pg_Worksheet_N_1031');
    end;

    [Test]
    [HandlerFunctions('RdListPlusH')]
    procedure ListPlusPage_Open_CaptionClassByWay_Lang1033()
    begin
        OpenListPlus('V', 1033);
        Check('OBS|open=[rxs@1033][rxn@1033][rxe@1033][rls@1033][pxs@1033][pxn@1033][pxe@1033][pls@1033] runs=rXS e=13 rXN e=13 rXT e=13 rX3 e=13 rXE e=13 pXS e=13 pXN e=13 pXT e=13 pX3 e=13 pXE e=13 rXS r=1 rXN r=1 rXT r=1 rX3 r=1 rXE r=1 pXS r=1 pXN r=1 pXT r=1 pX3 r=1 pXE r=1 |main:XS=answer rxs 1033;XN=LTCPQ,rxn;XT=rxt nocomma;X3=rx3 three;XE=;LS=answer rls 1033;CP=rCP cap;|lines:XS=answer pxs 1033;XN=LTCPQ,pxn;XT=pxt nocomma;X3=px3 three;XE=;LS=answer pls 1033;CP=pCP cap;|read=', 'Pg_ListPlus_V_1033');
        OpenListPlus('E', 1033);
        Check('OBS|open=[rxs@1033][rxn@1033][rxe@1033][rls@1033][pxs@1033][pxn@1033][pxe@1033][pls@1033] runs=rXS e=13 rXN e=13 rXT e=13 rX3 e=13 rXE e=13 pXS e=13 pXN e=13 pXT e=13 pX3 e=13 pXE e=13 rXS r=1 rXN r=1 rXT r=1 rX3 r=1 rXE r=1 pXS r=1 pXN r=1 pXT r=1 pX3 r=1 pXE r=1 |main:XS=answer rxs 1033;XN=LTCPQ,rxn;XT=rxt nocomma;X3=rx3 three;XE=;LS=answer rls 1033;CP=rCP cap;|lines:XS=answer pxs 1033;XN=LTCPQ,pxn;XT=pxt nocomma;X3=px3 three;XE=;LS=answer pls 1033;CP=pCP cap;|read=', 'Pg_ListPlus_E_1033');
        OpenListPlus('N', 1033);
        Check('OBS|open=[rxs@1033][rxn@1033][rxe@1033][rls@1033][pxs@1033][pxn@1033][pxe@1033][pls@1033] runs=rXS e=14 rXN e=14 rXT e=14 rX3 e=14 rXE e=14 pXS e=13 pXN e=13 pXT e=13 pX3 e=13 pXE e=13 pXS r=1 pXN r=1 pXT r=1 pX3 r=1 pXE r=1 |main:XS=answer rxs 1033;XN=LTCPQ,rxn;XT=rxt nocomma;X3=rx3 three;XE=;LS=answer rls 1033;CP=rCP cap;|lines:XS=answer pxs 1033;XN=LTCPQ,pxn;XT=pxt nocomma;X3=px3 three;XE=;LS=answer pls 1033;CP=pCP cap;|read=rXS e=2 rXN e=2 rXT e=2 rX3 e=2 rXE e=2', 'Pg_ListPlus_N_1033');
        OpenListPlus('T', 1033);
        Check('OBS|open=[rxs@1033][rxn@1033][rxe@1033][rls@1033][pxs@1033][pxn@1033][pxe@1033][pls@1033] runs=rXS e=14 rXN e=14 rXT e=14 rX3 e=14 rXE e=14 pXS e=13 pXN e=13 pXT e=13 pX3 e=13 pXE e=13 rXS r=1 rXN r=1 rXT r=1 rX3 r=1 rXE r=1 pXS r=1 pXN r=1 pXT r=1 pX3 r=1 pXE r=1 |main:XS=answer rxs 1033;XN=LTCPQ,rxn;XT=rxt nocomma;X3=rx3 three;XE=;LS=answer rls 1033;CP=rCP cap;|lines:XS=answer pxs 1033;XN=LTCPQ,pxn;XT=pxt nocomma;X3=px3 three;XE=;LS=answer pls 1033;CP=pCP cap;|read=', 'Pg_ListPlus_T_1033');
        OpenListPlus('R', 1033);
        Check('OBS|open=[rxs@1033][rxn@1033][rxe@1033][rls@1033][pxs@1033][pxn@1033][pxe@1033][pls@1033] runs=rXS e=13 rXN e=13 rXT e=13 rX3 e=13 rXE e=13 rXS r=2 rXN r=2 rXT r=2 rX3 r=2 rXE r=2 pXS e=13 pXN e=13 pXT e=13 pX3 e=13 pXE e=13 pXS r=1 pXN r=1 pXT r=1 pX3 r=1 pXE r=1 |main:XS=answer rxs 1033;XN=LTCPQ,rxn;XT=rxt nocomma;X3=rx3 three;XE=;LS=answer rls 1033;CP=rCP cap;|lines:XS=answer pxs 1033;XN=LTCPQ,pxn;XT=pxt nocomma;X3=px3 three;XE=;LS=answer pls 1033;CP=pCP cap;|read=', 'Pg_ListPlus_R_1033');
        OpenListPlus('M', 1033);
        Check('OBS|open=[rxs@1033][rxn@1033][rxe@1033][rls@1033][pxs@1033][pxn@1033][pxe@1033][pls@1033] runs=rXS e=15 rXN e=15 rXT e=15 rX3 e=15 rXE e=15 pXS e=13 pXN e=13 pXT e=13 pX3 e=13 pXE e=13 rXS r=1 rXN r=1 rXT r=1 rX3 r=1 rXE r=1 pXS r=1 pXN r=1 pXT r=1 pX3 r=1 pXE r=1 |main:XS=answer rxs 1033;XN=LTCPQ,rxn;XT=rxt nocomma;X3=rx3 three;XE=;LS=answer rls 1033;CP=rCP cap;|lines:XS=answer pxs 1033;XN=LTCPQ,pxn;XT=pxt nocomma;X3=px3 three;XE=;LS=answer pls 1033;CP=pCP cap;|read=', 'Pg_ListPlus_M_1033');
    end;

    [Test]
    [HandlerFunctions('RdListPlusH')]
    procedure ListPlusPage_Open_CaptionClassByWay_Lang1031()
    begin
        OpenListPlus('V', 1031);
        Check('OBS|open=[rxs@1031][rxn@1031][rxe@1031][rls@1031][pxs@1031][pxn@1031][pxe@1031][pls@1031] runs=rXS e=13 rXN e=13 rXT e=13 rX3 e=13 rXE e=13 pXS e=13 pXN e=13 pXT e=13 pX3 e=13 pXE e=13 rXS r=1 rXN r=1 rXT r=1 rX3 r=1 rXE r=1 pXS r=1 pXN r=1 pXT r=1 pX3 r=1 pXE r=1 |main:XS=answer rxs 1031;XN=LTCPQ,rxn;XT=rxt nocomma;X3=rx3 three;XE=;LS=answer rls 1031;CP=rCP cap [DE];|lines:XS=answer pxs 1031;XN=LTCPQ,pxn;XT=pxt nocomma;X3=px3 three;XE=;LS=answer pls 1031;CP=pCP cap [DE];|read=', 'Pg_ListPlus_V_1031');
        OpenListPlus('E', 1031);
        Check('OBS|open=[rxs@1031][rxn@1031][rxe@1031][rls@1031][pxs@1031][pxn@1031][pxe@1031][pls@1031] runs=rXS e=13 rXN e=13 rXT e=13 rX3 e=13 rXE e=13 pXS e=13 pXN e=13 pXT e=13 pX3 e=13 pXE e=13 rXS r=1 rXN r=1 rXT r=1 rX3 r=1 rXE r=1 pXS r=1 pXN r=1 pXT r=1 pX3 r=1 pXE r=1 |main:XS=answer rxs 1031;XN=LTCPQ,rxn;XT=rxt nocomma;X3=rx3 three;XE=;LS=answer rls 1031;CP=rCP cap [DE];|lines:XS=answer pxs 1031;XN=LTCPQ,pxn;XT=pxt nocomma;X3=px3 three;XE=;LS=answer pls 1031;CP=pCP cap [DE];|read=', 'Pg_ListPlus_E_1031');
        OpenListPlus('N', 1031);
        Check('OBS|open=[rxs@1031][rxn@1031][rxe@1031][rls@1031][pxs@1031][pxn@1031][pxe@1031][pls@1031] runs=rXS e=14 rXN e=14 rXT e=14 rX3 e=14 rXE e=14 pXS e=13 pXN e=13 pXT e=13 pX3 e=13 pXE e=13 pXS r=1 pXN r=1 pXT r=1 pX3 r=1 pXE r=1 |main:XS=answer rxs 1031;XN=LTCPQ,rxn;XT=rxt nocomma;X3=rx3 three;XE=;LS=answer rls 1031;CP=rCP cap [DE];|lines:XS=answer pxs 1031;XN=LTCPQ,pxn;XT=pxt nocomma;X3=px3 three;XE=;LS=answer pls 1031;CP=pCP cap [DE];|read=rXS e=2 rXN e=2 rXT e=2 rX3 e=2 rXE e=2', 'Pg_ListPlus_N_1031');
        OpenListPlus('T', 1031);
        Check('OBS|open=[rxs@1031][rxn@1031][rxe@1031][rls@1031][pxs@1031][pxn@1031][pxe@1031][pls@1031] runs=rXS e=14 rXN e=14 rXT e=14 rX3 e=14 rXE e=14 pXS e=13 pXN e=13 pXT e=13 pX3 e=13 pXE e=13 rXS r=1 rXN r=1 rXT r=1 rX3 r=1 rXE r=1 pXS r=1 pXN r=1 pXT r=1 pX3 r=1 pXE r=1 |main:XS=answer rxs 1031;XN=LTCPQ,rxn;XT=rxt nocomma;X3=rx3 three;XE=;LS=answer rls 1031;CP=rCP cap [DE];|lines:XS=answer pxs 1031;XN=LTCPQ,pxn;XT=pxt nocomma;X3=px3 three;XE=;LS=answer pls 1031;CP=pCP cap [DE];|read=', 'Pg_ListPlus_T_1031');
        OpenListPlus('R', 1031);
        Check('OBS|open=[rxs@1031][rxn@1031][rxe@1031][rls@1031][pxs@1031][pxn@1031][pxe@1031][pls@1031] runs=rXS e=13 rXN e=13 rXT e=13 rX3 e=13 rXE e=13 rXS r=2 rXN r=2 rXT r=2 rX3 r=2 rXE r=2 pXS e=13 pXN e=13 pXT e=13 pX3 e=13 pXE e=13 pXS r=1 pXN r=1 pXT r=1 pX3 r=1 pXE r=1 |main:XS=answer rxs 1031;XN=LTCPQ,rxn;XT=rxt nocomma;X3=rx3 three;XE=;LS=answer rls 1031;CP=rCP cap [DE];|lines:XS=answer pxs 1031;XN=LTCPQ,pxn;XT=pxt nocomma;X3=px3 three;XE=;LS=answer pls 1031;CP=pCP cap [DE];|read=', 'Pg_ListPlus_R_1031');
        OpenListPlus('M', 1031);
        Check('OBS|open=[rxs@1031][rxn@1031][rxe@1031][rls@1031][pxs@1031][pxn@1031][pxe@1031][pls@1031] runs=rXS e=15 rXN e=15 rXT e=15 rX3 e=15 rXE e=15 pXS e=13 pXN e=13 pXT e=13 pX3 e=13 pXE e=13 rXS r=1 rXN r=1 rXT r=1 rX3 r=1 rXE r=1 pXS r=1 pXN r=1 pXT r=1 pX3 r=1 pXE r=1 |main:XS=answer rxs 1031;XN=LTCPQ,rxn;XT=rxt nocomma;X3=rx3 three;XE=;LS=answer rls 1031;CP=rCP cap [DE];|lines:XS=answer pxs 1031;XN=LTCPQ,pxn;XT=pxt nocomma;X3=px3 three;XE=;LS=answer pls 1031;CP=pCP cap [DE];|read=', 'Pg_ListPlus_M_1031');
    end;

    [Test]
    [HandlerFunctions('RdListH')]
    procedure ListPage_Open_CaptionClassByWay_EmptyTable()
    begin
        EmptyTable := true;
        OpenList('V', 1033);
        Check('OBS|open=[rxs@1033][rxn@1033][rxe@1033][rls@1033][pxs@1033][pxn@1033][pxe@1033][pls@1033] runs=rXS e=13 rXN e=13 rXT e=13 rX3 e=13 rXE e=13 pXS e=13 pXN e=13 pXT e=13 pX3 e=13 pXE e=13 |main:XS=answer rxs 1033;XN=LTCPQ,rxn;XT=rxt nocomma;X3=rx3 three;XE=;LS=answer rls 1033;CP=rCP cap;|fact:XS=answer pxs 1033;XN=LTCPQ,pxn;XT=pxt nocomma;X3=px3 three;XE=;LS=answer pls 1033;CP=pCP cap;|read=', 'Pg_List_V_1033_Empty');
        OpenList('E', 1033);
        Check('OBS|open=[rxs@1033][rxn@1033][rxe@1033][rls@1033][pxs@1033][pxn@1033][pxe@1033][pls@1033] runs=rXS e=15 rXN e=15 rXT e=15 rX3 e=15 rXE e=15 pXS e=14 pXN e=14 pXT e=14 pX3 e=14 pXE e=14 |main:XS=answer rxs 1033;XN=LTCPQ,rxn;XT=rxt nocomma;X3=rx3 three;XE=;LS=answer rls 1033;CP=rCP cap;|fact:XS=answer pxs 1033;XN=LTCPQ,pxn;XT=pxt nocomma;X3=px3 three;XE=;LS=answer pls 1033;CP=pCP cap;|read=', 'Pg_List_E_1033_Empty');
        OpenList('N', 1033);
        Check('OBS|open=[rxs@1033][rxn@1033][rxe@1033][rls@1033][pxs@1033][pxn@1033][pxe@1033][pls@1033] runs=rXS e=13 rXN e=13 rXT e=13 rX3 e=13 rXE e=13 pXS e=14 pXN e=14 pXT e=14 pX3 e=14 pXE e=14 |main:XS=answer rxs 1033;XN=LTCPQ,rxn;XT=rxt nocomma;X3=rx3 three;XE=;LS=answer rls 1033;CP=rCP cap;|fact:XS=answer pxs 1033;XN=LTCPQ,pxn;XT=pxt nocomma;X3=px3 three;XE=;LS=answer pls 1033;CP=pCP cap;|read=', 'Pg_List_N_1033_Empty');
        OpenList('T', 1033);
        Check('OBS|open=[rxs@1033][rxn@1033][rxe@1033][rls@1033][pxs@1033][pxn@1033][pxe@1033][pls@1033] runs=rXS e=16 rXN e=16 rXT e=16 rX3 e=16 rXE e=16 pXS e=14 pXN e=14 pXT e=14 pX3 e=14 pXE e=14 |main:XS=answer rxs 1033;XN=LTCPQ,rxn;XT=rxt nocomma;X3=rx3 three;XE=;LS=answer rls 1033;CP=rCP cap;|fact:XS=answer pxs 1033;XN=LTCPQ,pxn;XT=pxt nocomma;X3=px3 three;XE=;LS=answer pls 1033;CP=pCP cap;|read=', 'Pg_List_T_1033_Empty');
        OpenList('M', 1033);
        Check('OBS|open=[rxs@1033][rxn@1033][rxe@1033][rls@1033][pxs@1033][pxn@1033][pxe@1033][pls@1033] runs=rXS e=17 rXN e=17 rXT e=17 rX3 e=17 rXE e=17 pXS e=14 pXN e=14 pXT e=14 pX3 e=14 pXE e=14 |main:XS=answer rxs 1033;XN=LTCPQ,rxn;XT=rxt nocomma;X3=rx3 three;XE=;LS=answer rls 1033;CP=rCP cap;|fact:XS=answer pxs 1033;XN=LTCPQ,pxn;XT=pxt nocomma;X3=px3 three;XE=;LS=answer pls 1033;CP=pCP cap;|read=', 'Pg_List_M_1033_Empty');
    end;

    [Test]
    [HandlerFunctions('RdDocumentH')]
    procedure DocumentPage_Open_CaptionClassByWay_EmptyTable()
    begin
        EmptyTable := true;
        OpenDocument('V', 1033);
        Check('OBS|open=[rxs@1033][rxn@1033][rxe@1033][rls@1033][pxs@1033][pxn@1033][pxe@1033][pls@1033] runs=rXS e=14 rXN e=14 rXT e=14 rX3 e=14 rXE e=14 pXS e=27 pXN e=27 pXT e=27 pX3 e=27 pXE e=27 |main:XS=answer rxs 1033;XN=LTCPQ,rxn;XT=rxt nocomma;X3=rx3 three;XE=;LS=answer rls 1033;CP=rCP cap;|lines:XS=answer pxs 1033;XN=LTCPQ,pxn;XT=pxt nocomma;X3=px3 three;XE=;LS=answer pls 1033;CP=pCP cap;|fact:XS=answer pxs 1033;XN=LTCPQ,pxn;XT=pxt nocomma;X3=px3 three;XE=;LS=answer pls 1033;CP=pCP cap;|read=', 'Pg_Document_V_1033_Empty');
        OpenDocument('E', 1033);
        Check('OBS|open=[rxs@1033][rxn@1033][rxe@1033][rls@1033][pxs@1033][pxn@1033][pxe@1033][pls@1033] runs=rXS e=15 rXN e=15 rXT e=15 rX3 e=15 rXE e=15 pXS e=29 pXN e=29 pXT e=29 pX3 e=29 pXE e=29 |main:XS=answer rxs 1033;XN=LTCPQ,rxn;XT=rxt nocomma;X3=rx3 three;XE=;LS=answer rls 1033;CP=rCP cap;|lines:XS=answer pxs 1033;XN=LTCPQ,pxn;XT=pxt nocomma;X3=px3 three;XE=;LS=answer pls 1033;CP=pCP cap;|fact:XS=answer pxs 1033;XN=LTCPQ,pxn;XT=pxt nocomma;X3=px3 three;XE=;LS=answer pls 1033;CP=pCP cap;|read=', 'Pg_Document_E_1033_Empty');
        OpenDocument('N', 1033);
        Check('OBS|open=[rxs@1033][rxn@1033][rxe@1033][rls@1033][pxs@1033][pxn@1033][pxe@1033][pls@1033] runs=rXS e=14 rXN e=14 rXT e=14 rX3 e=14 rXE e=14 pXS e=31 pXN e=31 pXT e=31 pX3 e=31 pXE e=31 |main:XS=answer rxs 1033;XN=LTCPQ,rxn;XT=rxt nocomma;X3=rx3 three;XE=;LS=answer rls 1033;CP=rCP cap;|lines:XS=answer pxs 1033;XN=LTCPQ,pxn;XT=pxt nocomma;X3=px3 three;XE=;LS=answer pls 1033;CP=pCP cap;|fact:XS=answer pxs 1033;XN=LTCPQ,pxn;XT=pxt nocomma;X3=px3 three;XE=;LS=answer pls 1033;CP=pCP cap;|read=rXS e=2 rXN e=2 rXT e=2 rX3 e=2 rXE e=2 pXS e=6 pXN e=6 pXT e=6 pX3 e=6 pXE e=6', 'Pg_Document_N_1033_Empty');
        OpenDocument('T', 1033);
        Check('OBS|open=[rxs@1033][rxn@1033][rxe@1033][rls@1033][pxs@1033][pxn@1033][pxe@1033][pls@1033] runs=rXS e=16 rXN e=16 rXT e=16 rX3 e=16 rXE e=16 pXS e=29 pXN e=29 pXT e=29 pX3 e=29 pXE e=29 |main:XS=answer rxs 1033;XN=LTCPQ,rxn;XT=rxt nocomma;X3=rx3 three;XE=;LS=answer rls 1033;CP=rCP cap;|lines:XS=answer pxs 1033;XN=LTCPQ,pxn;XT=pxt nocomma;X3=px3 three;XE=;LS=answer pls 1033;CP=pCP cap;|fact:XS=answer pxs 1033;XN=LTCPQ,pxn;XT=pxt nocomma;X3=px3 three;XE=;LS=answer pls 1033;CP=pCP cap;|read=', 'Pg_Document_T_1033_Empty');
        OpenDocument('M', 1033);
        Check('OBS|open=[rxs@1033][rxn@1033][rxe@1033][rls@1033][pxs@1033][pxn@1033][pxe@1033][pls@1033] runs=rXS e=17 rXN e=17 rXT e=17 rX3 e=17 rXE e=17 pXS e=29 pXN e=29 pXT e=29 pX3 e=29 pXE e=29 |main:XS=answer rxs 1033;XN=LTCPQ,rxn;XT=rxt nocomma;X3=rx3 three;XE=;LS=answer rls 1033;CP=rCP cap;|lines:XS=answer pxs 1033;XN=LTCPQ,pxn;XT=pxt nocomma;X3=px3 three;XE=;LS=answer pls 1033;CP=pCP cap;|fact:XS=answer pxs 1033;XN=LTCPQ,pxn;XT=pxt nocomma;X3=px3 three;XE=;LS=answer pls 1033;CP=pCP cap;|read=', 'Pg_Document_M_1033_Empty');
    end;

    [Test]
    [HandlerFunctions('RdWorksheetH')]
    procedure WorksheetPage_Open_CaptionClassByWay_EmptyTable()
    begin
        EmptyTable := true;
        OpenWorksheet('V', 1033);
        Check('OBS|open=[rxs@1033][rxn@1033][rxe@1033][rls@1033] runs=rXS e=15 rXN e=15 rXT e=15 rX3 e=15 rXE e=15 |main:XS=answer rxs 1033;XN=LTCPQ,rxn;XT=rxt nocomma;X3=rx3 three;XE=;LS=answer rls 1033;CP=rCP cap;|read=', 'Pg_Worksheet_V_1033_Empty');
        OpenWorksheet('E', 1033);
        Check('OBS|open=[rxs@1033][rxn@1033][rxe@1033][rls@1033] runs=rXS e=15 rXN e=15 rXT e=15 rX3 e=15 rXE e=15 |main:XS=answer rxs 1033;XN=LTCPQ,rxn;XT=rxt nocomma;X3=rx3 three;XE=;LS=answer rls 1033;CP=rCP cap;|read=', 'Pg_Worksheet_E_1033_Empty');
        OpenWorksheet('T', 1033);
        Check('OBS|open=[rxs@1033][rxn@1033][rxe@1033][rls@1033] runs=rXS e=16 rXN e=16 rXT e=16 rX3 e=16 rXE e=16 |main:XS=answer rxs 1033;XN=LTCPQ,rxn;XT=rxt nocomma;X3=rx3 three;XE=;LS=answer rls 1033;CP=rCP cap;|read=', 'Pg_Worksheet_T_1033_Empty');
        OpenWorksheet('M', 1033);
        Check('OBS|open=[rxs@1033][rxn@1033][rxe@1033][rls@1033] runs=rXS e=17 rXN e=17 rXT e=17 rX3 e=17 rXE e=17 |main:XS=answer rxs 1033;XN=LTCPQ,rxn;XT=rxt nocomma;X3=rx3 three;XE=;LS=answer rls 1033;CP=rCP cap;|read=', 'Pg_Worksheet_M_1033_Empty');
    end;

    [Test]
    procedure WorksheetPage_OpenNew_Refused_EmptyTable()
    begin
        EmptyTable := true;
        Init();
        GlobalLanguage(1033);
        asserterror OpenNewOfWorksheet();
        Out := GetLastErrorText();
        Check('The view mode ''Create'' is not supported by the page ID ''97726''.', 'Pg_Worksheet_N_1033_Empty');
    end;

    [Test]
    [HandlerFunctions('RdListPlusH')]
    procedure ListPlusPage_Open_CaptionClassByWay_EmptyTable()
    begin
        EmptyTable := true;
        OpenListPlus('V', 1033);
        Check('OBS|open=[rxs@1033][rxn@1033][rxe@1033][rls@1033][pxs@1033][pxn@1033][pxe@1033][pls@1033] runs=rXS e=14 rXN e=14 rXT e=14 rX3 e=14 rXE e=14 pXS e=15 pXN e=15 pXT e=15 pX3 e=15 pXE e=15 |main:XS=answer rxs 1033;XN=LTCPQ,rxn;XT=rxt nocomma;X3=rx3 three;XE=;LS=answer rls 1033;CP=rCP cap;|lines:XS=answer pxs 1033;XN=LTCPQ,pxn;XT=pxt nocomma;X3=px3 three;XE=;LS=answer pls 1033;CP=pCP cap;|read=', 'Pg_ListPlus_V_1033_Empty');
        OpenListPlus('E', 1033);
        Check('OBS|open=[rxs@1033][rxn@1033][rxe@1033][rls@1033][pxs@1033][pxn@1033][pxe@1033][pls@1033] runs=rXS e=15 rXN e=15 rXT e=15 rX3 e=15 rXE e=15 pXS e=17 pXN e=17 pXT e=17 pX3 e=17 pXE e=17 |main:XS=answer rxs 1033;XN=LTCPQ,rxn;XT=rxt nocomma;X3=rx3 three;XE=;LS=answer rls 1033;CP=rCP cap;|lines:XS=answer pxs 1033;XN=LTCPQ,pxn;XT=pxt nocomma;X3=px3 three;XE=;LS=answer pls 1033;CP=pCP cap;|read=', 'Pg_ListPlus_E_1033_Empty');
        OpenListPlus('N', 1033);
        Check('OBS|open=[rxs@1033][rxn@1033][rxe@1033][rls@1033][pxs@1033][pxn@1033][pxe@1033][pls@1033] runs=rXS e=14 rXN e=14 rXT e=14 rX3 e=14 rXE e=14 pXS e=17 pXN e=17 pXT e=17 pX3 e=17 pXE e=17 |main:XS=answer rxs 1033;XN=LTCPQ,rxn;XT=rxt nocomma;X3=rx3 three;XE=;LS=answer rls 1033;CP=rCP cap;|lines:XS=answer pxs 1033;XN=LTCPQ,pxn;XT=pxt nocomma;X3=px3 three;XE=;LS=answer pls 1033;CP=pCP cap;|read=rXS e=2 rXN e=2 rXT e=2 rX3 e=2 rXE e=2', 'Pg_ListPlus_N_1033_Empty');
        OpenListPlus('T', 1033);
        Check('OBS|open=[rxs@1033][rxn@1033][rxe@1033][rls@1033][pxs@1033][pxn@1033][pxe@1033][pls@1033] runs=rXS e=16 rXN e=16 rXT e=16 rX3 e=16 rXE e=16 pXS e=17 pXN e=17 pXT e=17 pX3 e=17 pXE e=17 |main:XS=answer rxs 1033;XN=LTCPQ,rxn;XT=rxt nocomma;X3=rx3 three;XE=;LS=answer rls 1033;CP=rCP cap;|lines:XS=answer pxs 1033;XN=LTCPQ,pxn;XT=pxt nocomma;X3=px3 three;XE=;LS=answer pls 1033;CP=pCP cap;|read=', 'Pg_ListPlus_T_1033_Empty');
        OpenListPlus('M', 1033);
        Check('OBS|open=[rxs@1033][rxn@1033][rxe@1033][rls@1033][pxs@1033][pxn@1033][pxe@1033][pls@1033] runs=rXS e=17 rXN e=17 rXT e=17 rX3 e=17 rXE e=17 pXS e=17 pXN e=17 pXT e=17 pX3 e=17 pXE e=17 |main:XS=answer rxs 1033;XN=LTCPQ,rxn;XT=rxt nocomma;X3=rx3 three;XE=;LS=answer rls 1033;CP=rCP cap;|lines:XS=answer pxs 1033;XN=LTCPQ,pxn;XT=pxt nocomma;X3=px3 three;XE=;LS=answer pls 1033;CP=pCP cap;|read=', 'Pg_ListPlus_M_1033_Empty');
    end;

    local procedure OpenList(Way: Text; L: Integer)
    var
        P: TestPage "LT CapPg List";
        R: Record "LT CapPg Row";
    begin
        Init();
        GlobalLanguage(L);
        case Way of
            'V':
                begin
                    P.OpenView();
                    RdList(P);
                    P.Close();
                end;
            'E':
                begin
                    P.OpenEdit();
                    RdList(P);
                    P.Close();
                end;
            'N':
                begin
                    P.OpenNew();
                    RdList(P);
                    P.Close();
                end;
            'T':
                begin
                    P.Trap();
                    Page.Run(Page::"LT CapPg List");
                    RdList(P);
                    P.Close();
                end;
            'R':
                begin
                    R.FindFirst();
                    P.Trap();
                    Page.Run(Page::"LT CapPg List", R);
                    RdList(P);
                    P.Close();
                end;
            'M':
                begin
                    Page.RunModal(Page::"LT CapPg List");
                end;
        end;
        GlobalLanguage(1033);
    end;

    [ModalPageHandler]
    procedure RdListH(var P: TestPage "LT CapPg List")
    begin
        RdList(P);
    end;

    local procedure RdList(var P: TestPage "LT CapPg List")
    begin
        Out += '|open=' + Log.Take() + ' runs=' + Log.TakeRuns();
        Out += '|main:XS=' + P.XS.Caption() + ';' + 'XN=' + P.XN.Caption() + ';' + 'XT=' + P.XT.Caption() + ';' + 'X3=' + P.X3.Caption() + ';' + 'XE=' + P.XE.Caption() + ';' + 'LS=' + P.LS.Caption() + ';' + 'CP=' + P.CP.Caption() + ';';
        Out += '|fact:XS=' + P.Fact.XS.Caption() + ';' + 'XN=' + P.Fact.XN.Caption() + ';' + 'XT=' + P.Fact.XT.Caption() + ';' + 'X3=' + P.Fact.X3.Caption() + ';' + 'XE=' + P.Fact.XE.Caption() + ';' + 'LS=' + P.Fact.LS.Caption() + ';' + 'CP=' + P.Fact.CP.Caption() + ';';
        Out += '|read=' + Log.Take() + Log.TakeRuns();
    end;

    local procedure OpenDocument(Way: Text; L: Integer)
    var
        P: TestPage "LT CapPg Document";
        R: Record "LT CapPg Row";
    begin
        Init();
        GlobalLanguage(L);
        case Way of
            'V':
                begin
                    P.OpenView();
                    RdDocument(P);
                    P.Close();
                end;
            'E':
                begin
                    P.OpenEdit();
                    RdDocument(P);
                    P.Close();
                end;
            'N':
                begin
                    P.OpenNew();
                    RdDocument(P);
                    P.Close();
                end;
            'T':
                begin
                    P.Trap();
                    Page.Run(Page::"LT CapPg Document");
                    RdDocument(P);
                    P.Close();
                end;
            'R':
                begin
                    R.FindFirst();
                    P.Trap();
                    Page.Run(Page::"LT CapPg Document", R);
                    RdDocument(P);
                    P.Close();
                end;
            'M':
                begin
                    Page.RunModal(Page::"LT CapPg Document");
                end;
        end;
        GlobalLanguage(1033);
    end;

    [ModalPageHandler]
    procedure RdDocumentH(var P: TestPage "LT CapPg Document")
    begin
        RdDocument(P);
    end;

    local procedure RdDocument(var P: TestPage "LT CapPg Document")
    begin
        Out += '|open=' + Log.Take() + ' runs=' + Log.TakeRuns();
        Out += '|main:XS=' + P.XS.Caption() + ';' + 'XN=' + P.XN.Caption() + ';' + 'XT=' + P.XT.Caption() + ';' + 'X3=' + P.X3.Caption() + ';' + 'XE=' + P.XE.Caption() + ';' + 'LS=' + P.LS.Caption() + ';' + 'CP=' + P.CP.Caption() + ';';
        Out += '|lines:XS=' + P.Lines.XS.Caption() + ';' + 'XN=' + P.Lines.XN.Caption() + ';' + 'XT=' + P.Lines.XT.Caption() + ';' + 'X3=' + P.Lines.X3.Caption() + ';' + 'XE=' + P.Lines.XE.Caption() + ';' + 'LS=' + P.Lines.LS.Caption() + ';' + 'CP=' + P.Lines.CP.Caption() + ';';
        Out += '|fact:XS=' + P.Fact.XS.Caption() + ';' + 'XN=' + P.Fact.XN.Caption() + ';' + 'XT=' + P.Fact.XT.Caption() + ';' + 'X3=' + P.Fact.X3.Caption() + ';' + 'XE=' + P.Fact.XE.Caption() + ';' + 'LS=' + P.Fact.LS.Caption() + ';' + 'CP=' + P.Fact.CP.Caption() + ';';
        Out += '|read=' + Log.Take() + Log.TakeRuns();
    end;

    local procedure OpenNewOfWorksheet()
    var
        P: TestPage "LT CapPg Worksheet";
    begin
        P.OpenNew();
    end;

    local procedure OpenWorksheet(Way: Text; L: Integer)
    var
        P: TestPage "LT CapPg Worksheet";
        R: Record "LT CapPg Row";
    begin
        Init();
        GlobalLanguage(L);
        case Way of
            'V':
                begin
                    P.OpenView();
                    RdWorksheet(P);
                    P.Close();
                end;
            'E':
                begin
                    P.OpenEdit();
                    RdWorksheet(P);
                    P.Close();
                end;
            'T':
                begin
                    P.Trap();
                    Page.Run(Page::"LT CapPg Worksheet");
                    RdWorksheet(P);
                    P.Close();
                end;
            'R':
                begin
                    R.FindFirst();
                    P.Trap();
                    Page.Run(Page::"LT CapPg Worksheet", R);
                    RdWorksheet(P);
                    P.Close();
                end;
            'M':
                begin
                    Page.RunModal(Page::"LT CapPg Worksheet");
                end;
        end;
        GlobalLanguage(1033);
    end;

    [ModalPageHandler]
    procedure RdWorksheetH(var P: TestPage "LT CapPg Worksheet")
    begin
        RdWorksheet(P);
    end;

    local procedure RdWorksheet(var P: TestPage "LT CapPg Worksheet")
    begin
        Out += '|open=' + Log.Take() + ' runs=' + Log.TakeRuns();
        Out += '|main:XS=' + P.XS.Caption() + ';' + 'XN=' + P.XN.Caption() + ';' + 'XT=' + P.XT.Caption() + ';' + 'X3=' + P.X3.Caption() + ';' + 'XE=' + P.XE.Caption() + ';' + 'LS=' + P.LS.Caption() + ';' + 'CP=' + P.CP.Caption() + ';';
        Out += '|read=' + Log.Take() + Log.TakeRuns();
    end;

    local procedure OpenListPlus(Way: Text; L: Integer)
    var
        P: TestPage "LT CapPg ListPlus";
        R: Record "LT CapPg Row";
    begin
        Init();
        GlobalLanguage(L);
        case Way of
            'V':
                begin
                    P.OpenView();
                    RdListPlus(P);
                    P.Close();
                end;
            'E':
                begin
                    P.OpenEdit();
                    RdListPlus(P);
                    P.Close();
                end;
            'N':
                begin
                    P.OpenNew();
                    RdListPlus(P);
                    P.Close();
                end;
            'T':
                begin
                    P.Trap();
                    Page.Run(Page::"LT CapPg ListPlus");
                    RdListPlus(P);
                    P.Close();
                end;
            'R':
                begin
                    R.FindFirst();
                    P.Trap();
                    Page.Run(Page::"LT CapPg ListPlus", R);
                    RdListPlus(P);
                    P.Close();
                end;
            'M':
                begin
                    Page.RunModal(Page::"LT CapPg ListPlus");
                end;
        end;
        GlobalLanguage(1033);
    end;

    [ModalPageHandler]
    procedure RdListPlusH(var P: TestPage "LT CapPg ListPlus")
    begin
        RdListPlus(P);
    end;

    local procedure RdListPlus(var P: TestPage "LT CapPg ListPlus")
    begin
        Out += '|open=' + Log.Take() + ' runs=' + Log.TakeRuns();
        Out += '|main:XS=' + P.XS.Caption() + ';' + 'XN=' + P.XN.Caption() + ';' + 'XT=' + P.XT.Caption() + ';' + 'X3=' + P.X3.Caption() + ';' + 'XE=' + P.XE.Caption() + ';' + 'LS=' + P.LS.Caption() + ';' + 'CP=' + P.CP.Caption() + ';';
        Out += '|lines:XS=' + P.Lines.XS.Caption() + ';' + 'XN=' + P.Lines.XN.Caption() + ';' + 'XT=' + P.Lines.XT.Caption() + ';' + 'X3=' + P.Lines.X3.Caption() + ';' + 'XE=' + P.Lines.XE.Caption() + ';' + 'LS=' + P.Lines.LS.Caption() + ';' + 'CP=' + P.Lines.CP.Caption() + ';';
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
