// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-captionclass-property
// Scope: in-scope
// Fixtures used: own pages of LtCapPgPages.al, log 97721, resolver 97722; translation units in the de-DE file
// CaptionClass of fields at the open of a page, by PageType (ListPart, CardPart, Card, Card) and way of opening
// Each assert names its cell: Pg_<page>_<way>_<language>; V OpenView, E OpenEdit, N OpenNew, T Page.Run, R Page.Run with a
// record, M Page.RunModal. open = resolver events of the open (each listed once), runs = expression runs of the open (e with a
// blank record, r with the row), main / lines / fact = field captions per page part, read = events and runs of those reads.
// Probe: written against real BC 28.5 (al-runner issue 11286).
// The *_EmptyTable tests are the same cells over a source table with no row.
// BC versions: 27.0+

codeunit 97723 "LT CapPg Card And Part Open"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Log: Codeunit "LT CapPg Log";
        Out: Text;
        EmptyTable: Boolean;

    [Test]
    [HandlerFunctions('RdListPartH')]
    procedure ListPartPage_Open_CaptionClassByWay_Lang1033()
    begin
        OpenListPart('V', 1033);
        Check('OBS|open=[pxs@1033][pxn@1033][pxe@1033][pls@1033] runs=pXS e=12 pXN e=12 pXT e=12 pX3 e=12 pXE e=12 pXS r=1 pXN r=1 pXT r=1 pX3 r=1 pXE r=1 |main:XS=answer pxs 1033;XN=LTCPQ,pxn;XT=pxt nocomma;X3=px3 three;XE=;LS=answer pls 1033;CP=pCP cap;|read=', 'Pg_ListPart_V_1033');
        OpenListPart('E', 1033);
        Check('OBS|open=[pxs@1033][pxn@1033][pxe@1033][pls@1033] runs=pXS e=12 pXN e=12 pXT e=12 pX3 e=12 pXE e=12 pXS r=1 pXN r=1 pXT r=1 pX3 r=1 pXE r=1 |main:XS=answer pxs 1033;XN=LTCPQ,pxn;XT=pxt nocomma;X3=px3 three;XE=;LS=answer pls 1033;CP=pCP cap;|read=', 'Pg_ListPart_E_1033');
        OpenListPart('N', 1033);
        Check('OBS|open=[pxs@1033][pxn@1033][pxe@1033][pls@1033] runs=pXS e=13 pXN e=13 pXT e=13 pX3 e=13 pXE e=13 |main:XS=answer pxs 1033;XN=LTCPQ,pxn;XT=pxt nocomma;X3=px3 three;XE=;LS=answer pls 1033;CP=pCP cap;|read=', 'Pg_ListPart_N_1033');
        OpenListPart('T', 1033);
        Check('OBS|open=[pxs@1033][pxn@1033][pxe@1033][pls@1033] runs=pXS e=13 pXN e=13 pXT e=13 pX3 e=13 pXE e=13 pXS r=1 pXN r=1 pXT r=1 pX3 r=1 pXE r=1 |main:XS=answer pxs 1033;XN=LTCPQ,pxn;XT=pxt nocomma;X3=px3 three;XE=;LS=answer pls 1033;CP=pCP cap;|read=', 'Pg_ListPart_T_1033');
        OpenListPart('R', 1033);
        Check('OBS|open=[pxs@1033][pxn@1033][pxe@1033][pls@1033] runs=pXS e=12 pXN e=12 pXT e=12 pX3 e=12 pXE e=12 pXS r=2 pXN r=2 pXT r=2 pX3 r=2 pXE r=2 |main:XS=answer pxs 1033;XN=LTCPQ,pxn;XT=pxt nocomma;X3=px3 three;XE=;LS=answer pls 1033;CP=pCP cap;|read=', 'Pg_ListPart_R_1033');
        OpenListPart('M', 1033);
        Check('OBS|open=[pxs@1033][pxn@1033][pxe@1033][pls@1033] runs=pXS e=13 pXN e=13 pXT e=13 pX3 e=13 pXE e=13 pXS r=1 pXN r=1 pXT r=1 pX3 r=1 pXE r=1 |main:XS=answer pxs 1033;XN=LTCPQ,pxn;XT=pxt nocomma;X3=px3 three;XE=;LS=answer pls 1033;CP=pCP cap;|read=', 'Pg_ListPart_M_1033');
    end;

    [Test]
    [HandlerFunctions('RdListPartH')]
    procedure ListPartPage_Open_CaptionClassByWay_Lang1031()
    begin
        OpenListPart('V', 1031);
        Check('OBS|open=[pxs@1031][pxn@1031][pxe@1031][pls@1031] runs=pXS e=12 pXN e=12 pXT e=12 pX3 e=12 pXE e=12 pXS r=1 pXN r=1 pXT r=1 pX3 r=1 pXE r=1 |main:XS=answer pxs 1031;XN=LTCPQ,pxn;XT=pxt nocomma;X3=px3 three;XE=;LS=answer pls 1031;CP=pCP cap [DE];|read=', 'Pg_ListPart_V_1031');
        OpenListPart('E', 1031);
        Check('OBS|open=[pxs@1031][pxn@1031][pxe@1031][pls@1031] runs=pXS e=12 pXN e=12 pXT e=12 pX3 e=12 pXE e=12 pXS r=1 pXN r=1 pXT r=1 pX3 r=1 pXE r=1 |main:XS=answer pxs 1031;XN=LTCPQ,pxn;XT=pxt nocomma;X3=px3 three;XE=;LS=answer pls 1031;CP=pCP cap [DE];|read=', 'Pg_ListPart_E_1031');
        OpenListPart('N', 1031);
        Check('OBS|open=[pxs@1031][pxn@1031][pxe@1031][pls@1031] runs=pXS e=13 pXN e=13 pXT e=13 pX3 e=13 pXE e=13 |main:XS=answer pxs 1031;XN=LTCPQ,pxn;XT=pxt nocomma;X3=px3 three;XE=;LS=answer pls 1031;CP=pCP cap [DE];|read=', 'Pg_ListPart_N_1031');
        OpenListPart('T', 1031);
        Check('OBS|open=[pxs@1031][pxn@1031][pxe@1031][pls@1031] runs=pXS e=13 pXN e=13 pXT e=13 pX3 e=13 pXE e=13 pXS r=1 pXN r=1 pXT r=1 pX3 r=1 pXE r=1 |main:XS=answer pxs 1031;XN=LTCPQ,pxn;XT=pxt nocomma;X3=px3 three;XE=;LS=answer pls 1031;CP=pCP cap [DE];|read=', 'Pg_ListPart_T_1031');
        OpenListPart('R', 1031);
        Check('OBS|open=[pxs@1031][pxn@1031][pxe@1031][pls@1031] runs=pXS e=12 pXN e=12 pXT e=12 pX3 e=12 pXE e=12 pXS r=2 pXN r=2 pXT r=2 pX3 r=2 pXE r=2 |main:XS=answer pxs 1031;XN=LTCPQ,pxn;XT=pxt nocomma;X3=px3 three;XE=;LS=answer pls 1031;CP=pCP cap [DE];|read=', 'Pg_ListPart_R_1031');
        OpenListPart('M', 1031);
        Check('OBS|open=[pxs@1031][pxn@1031][pxe@1031][pls@1031] runs=pXS e=13 pXN e=13 pXT e=13 pX3 e=13 pXE e=13 pXS r=1 pXN r=1 pXT r=1 pX3 r=1 pXE r=1 |main:XS=answer pxs 1031;XN=LTCPQ,pxn;XT=pxt nocomma;X3=px3 three;XE=;LS=answer pls 1031;CP=pCP cap [DE];|read=', 'Pg_ListPart_M_1031');
    end;

    [Test]
    [HandlerFunctions('RdCardPartH')]
    procedure CardPartPage_Open_CaptionClassByWay_Lang1033()
    begin
        OpenCardPart('V', 1033);
        Check('OBS|open=[pxs@1033][pxn@1033][pxe@1033][pls@1033] runs=pXS e=12 pXN e=12 pXT e=12 pX3 e=12 pXE e=12 pXS r=1 pXN r=1 pXT r=1 pX3 r=1 pXE r=1 |main:XS=answer pxs 1033;XN=LTCPQ,pxn;XT=pxt nocomma;X3=px3 three;XE=;LS=answer pls 1033;CP=pCP cap;|read=', 'Pg_CardPart_V_1033');
        OpenCardPart('E', 1033);
        Check('OBS|open=[pxs@1033][pxn@1033][pxe@1033][pls@1033] runs=pXS e=12 pXN e=12 pXT e=12 pX3 e=12 pXE e=12 pXS r=1 pXN r=1 pXT r=1 pX3 r=1 pXE r=1 |main:XS=answer pxs 1033;XN=LTCPQ,pxn;XT=pxt nocomma;X3=px3 three;XE=;LS=answer pls 1033;CP=pCP cap;|read=', 'Pg_CardPart_E_1033');
        OpenCardPart('N', 1033);
        Check('OBS|open=[pxs@1033][pxn@1033][pxe@1033][pls@1033] runs=pXS e=13 pXN e=13 pXT e=13 pX3 e=13 pXE e=13 |main:XS=answer pxs 1033;XN=LTCPQ,pxn;XT=pxt nocomma;X3=px3 three;XE=;LS=answer pls 1033;CP=pCP cap;|read=', 'Pg_CardPart_N_1033');
        OpenCardPart('T', 1033);
        Check('OBS|open=[pxs@1033][pxn@1033][pxe@1033][pls@1033] runs=pXS e=13 pXN e=13 pXT e=13 pX3 e=13 pXE e=13 pXS r=1 pXN r=1 pXT r=1 pX3 r=1 pXE r=1 |main:XS=answer pxs 1033;XN=LTCPQ,pxn;XT=pxt nocomma;X3=px3 three;XE=;LS=answer pls 1033;CP=pCP cap;|read=', 'Pg_CardPart_T_1033');
        OpenCardPart('R', 1033);
        Check('OBS|open=[pxs@1033][pxn@1033][pxe@1033][pls@1033] runs=pXS e=12 pXN e=12 pXT e=12 pX3 e=12 pXE e=12 pXS r=2 pXN r=2 pXT r=2 pX3 r=2 pXE r=2 |main:XS=answer pxs 1033;XN=LTCPQ,pxn;XT=pxt nocomma;X3=px3 three;XE=;LS=answer pls 1033;CP=pCP cap;|read=', 'Pg_CardPart_R_1033');
        OpenCardPart('M', 1033);
        Check('OBS|open=[pxs@1033][pxn@1033][pxe@1033][pls@1033] runs=pXS e=14 pXN e=14 pXT e=14 pX3 e=14 pXE e=14 pXS r=1 pXN r=1 pXT r=1 pX3 r=1 pXE r=1 |main:XS=answer pxs 1033;XN=LTCPQ,pxn;XT=pxt nocomma;X3=px3 three;XE=;LS=answer pls 1033;CP=pCP cap;|read=', 'Pg_CardPart_M_1033');
    end;

    [Test]
    [HandlerFunctions('RdCardPartH')]
    procedure CardPartPage_Open_CaptionClassByWay_Lang1031()
    begin
        OpenCardPart('V', 1031);
        Check('OBS|open=[pxs@1031][pxn@1031][pxe@1031][pls@1031] runs=pXS e=12 pXN e=12 pXT e=12 pX3 e=12 pXE e=12 pXS r=1 pXN r=1 pXT r=1 pX3 r=1 pXE r=1 |main:XS=answer pxs 1031;XN=LTCPQ,pxn;XT=pxt nocomma;X3=px3 three;XE=;LS=answer pls 1031;CP=pCP cap [DE];|read=', 'Pg_CardPart_V_1031');
        OpenCardPart('E', 1031);
        Check('OBS|open=[pxs@1031][pxn@1031][pxe@1031][pls@1031] runs=pXS e=12 pXN e=12 pXT e=12 pX3 e=12 pXE e=12 pXS r=1 pXN r=1 pXT r=1 pX3 r=1 pXE r=1 |main:XS=answer pxs 1031;XN=LTCPQ,pxn;XT=pxt nocomma;X3=px3 three;XE=;LS=answer pls 1031;CP=pCP cap [DE];|read=', 'Pg_CardPart_E_1031');
        OpenCardPart('N', 1031);
        Check('OBS|open=[pxs@1031][pxn@1031][pxe@1031][pls@1031] runs=pXS e=13 pXN e=13 pXT e=13 pX3 e=13 pXE e=13 |main:XS=answer pxs 1031;XN=LTCPQ,pxn;XT=pxt nocomma;X3=px3 three;XE=;LS=answer pls 1031;CP=pCP cap [DE];|read=', 'Pg_CardPart_N_1031');
        OpenCardPart('T', 1031);
        Check('OBS|open=[pxs@1031][pxn@1031][pxe@1031][pls@1031] runs=pXS e=13 pXN e=13 pXT e=13 pX3 e=13 pXE e=13 pXS r=1 pXN r=1 pXT r=1 pX3 r=1 pXE r=1 |main:XS=answer pxs 1031;XN=LTCPQ,pxn;XT=pxt nocomma;X3=px3 three;XE=;LS=answer pls 1031;CP=pCP cap [DE];|read=', 'Pg_CardPart_T_1031');
        OpenCardPart('R', 1031);
        Check('OBS|open=[pxs@1031][pxn@1031][pxe@1031][pls@1031] runs=pXS e=12 pXN e=12 pXT e=12 pX3 e=12 pXE e=12 pXS r=2 pXN r=2 pXT r=2 pX3 r=2 pXE r=2 |main:XS=answer pxs 1031;XN=LTCPQ,pxn;XT=pxt nocomma;X3=px3 three;XE=;LS=answer pls 1031;CP=pCP cap [DE];|read=', 'Pg_CardPart_R_1031');
        OpenCardPart('M', 1031);
        Check('OBS|open=[pxs@1031][pxn@1031][pxe@1031][pls@1031] runs=pXS e=14 pXN e=14 pXT e=14 pX3 e=14 pXE e=14 pXS r=1 pXN r=1 pXT r=1 pX3 r=1 pXE r=1 |main:XS=answer pxs 1031;XN=LTCPQ,pxn;XT=pxt nocomma;X3=px3 three;XE=;LS=answer pls 1031;CP=pCP cap [DE];|read=', 'Pg_CardPart_M_1031');
    end;

    [Test]
    [HandlerFunctions('RdCardH')]
    procedure CardPage_Open_CaptionClassByWay_Lang1033()
    begin
        OpenCard('V', 1033);
        Check('OBS|open=[rxs@1033][rxn@1033][rxe@1033][rls@1033] runs=rXS e=13 rXN e=13 rXT e=13 rX3 e=13 rXE e=13 rXS r=1 rXN r=1 rXT r=1 rX3 r=1 rXE r=1 |main:XS=answer rxs 1033;XN=LTCPQ,rxn;XT=rxt nocomma;X3=rx3 three;XE=;LS=answer rls 1033;CP=rCP cap;|read=', 'Pg_Card_V_1033');
        OpenCard('E', 1033);
        Check('OBS|open=[rxs@1033][rxn@1033][rxe@1033][rls@1033] runs=rXS e=13 rXN e=13 rXT e=13 rX3 e=13 rXE e=13 rXS r=1 rXN r=1 rXT r=1 rX3 r=1 rXE r=1 |main:XS=answer rxs 1033;XN=LTCPQ,rxn;XT=rxt nocomma;X3=rx3 three;XE=;LS=answer rls 1033;CP=rCP cap;|read=', 'Pg_Card_E_1033');
        OpenCard('N', 1033);
        Check('OBS|open=[rxs@1033][rxn@1033][rxe@1033][rls@1033] runs=rXS e=14 rXN e=14 rXT e=14 rX3 e=14 rXE e=14 |main:XS=answer rxs 1033;XN=LTCPQ,rxn;XT=rxt nocomma;X3=rx3 three;XE=;LS=answer rls 1033;CP=rCP cap;|read=', 'Pg_Card_N_1033');
        OpenCard('T', 1033);
        Check('OBS|open=[rxs@1033][rxn@1033][rxe@1033][rls@1033] runs=rXS e=14 rXN e=14 rXT e=14 rX3 e=14 rXE e=14 rXS r=1 rXN r=1 rXT r=1 rX3 r=1 rXE r=1 |main:XS=answer rxs 1033;XN=LTCPQ,rxn;XT=rxt nocomma;X3=rx3 three;XE=;LS=answer rls 1033;CP=rCP cap;|read=', 'Pg_Card_T_1033');
        OpenCard('R', 1033);
        Check('OBS|open=[rxs@1033][rxn@1033][rxe@1033][rls@1033] runs=rXS e=13 rXN e=13 rXT e=13 rX3 e=13 rXE e=13 rXS r=2 rXN r=2 rXT r=2 rX3 r=2 rXE r=2 |main:XS=answer rxs 1033;XN=LTCPQ,rxn;XT=rxt nocomma;X3=rx3 three;XE=;LS=answer rls 1033;CP=rCP cap;|read=', 'Pg_Card_R_1033');
        OpenCard('M', 1033);
        Check('OBS|open=[rxs@1033][rxn@1033][rxe@1033][rls@1033] runs=rXS e=15 rXN e=15 rXT e=15 rX3 e=15 rXE e=15 rXS r=1 rXN r=1 rXT r=1 rX3 r=1 rXE r=1 |main:XS=answer rxs 1033;XN=LTCPQ,rxn;XT=rxt nocomma;X3=rx3 three;XE=;LS=answer rls 1033;CP=rCP cap;|read=', 'Pg_Card_M_1033');
    end;

    [Test]
    [HandlerFunctions('RdCardH')]
    procedure CardPage_Open_CaptionClassByWay_Lang1031()
    begin
        OpenCard('V', 1031);
        Check('OBS|open=[rxs@1031][rxn@1031][rxe@1031][rls@1031] runs=rXS e=13 rXN e=13 rXT e=13 rX3 e=13 rXE e=13 rXS r=1 rXN r=1 rXT r=1 rX3 r=1 rXE r=1 |main:XS=answer rxs 1031;XN=LTCPQ,rxn;XT=rxt nocomma;X3=rx3 three;XE=;LS=answer rls 1031;CP=rCP cap [DE];|read=', 'Pg_Card_V_1031');
        OpenCard('E', 1031);
        Check('OBS|open=[rxs@1031][rxn@1031][rxe@1031][rls@1031] runs=rXS e=13 rXN e=13 rXT e=13 rX3 e=13 rXE e=13 rXS r=1 rXN r=1 rXT r=1 rX3 r=1 rXE r=1 |main:XS=answer rxs 1031;XN=LTCPQ,rxn;XT=rxt nocomma;X3=rx3 three;XE=;LS=answer rls 1031;CP=rCP cap [DE];|read=', 'Pg_Card_E_1031');
        OpenCard('N', 1031);
        Check('OBS|open=[rxs@1031][rxn@1031][rxe@1031][rls@1031] runs=rXS e=14 rXN e=14 rXT e=14 rX3 e=14 rXE e=14 |main:XS=answer rxs 1031;XN=LTCPQ,rxn;XT=rxt nocomma;X3=rx3 three;XE=;LS=answer rls 1031;CP=rCP cap [DE];|read=', 'Pg_Card_N_1031');
        OpenCard('T', 1031);
        Check('OBS|open=[rxs@1031][rxn@1031][rxe@1031][rls@1031] runs=rXS e=14 rXN e=14 rXT e=14 rX3 e=14 rXE e=14 rXS r=1 rXN r=1 rXT r=1 rX3 r=1 rXE r=1 |main:XS=answer rxs 1031;XN=LTCPQ,rxn;XT=rxt nocomma;X3=rx3 three;XE=;LS=answer rls 1031;CP=rCP cap [DE];|read=', 'Pg_Card_T_1031');
        OpenCard('R', 1031);
        Check('OBS|open=[rxs@1031][rxn@1031][rxe@1031][rls@1031] runs=rXS e=13 rXN e=13 rXT e=13 rX3 e=13 rXE e=13 rXS r=2 rXN r=2 rXT r=2 rX3 r=2 rXE r=2 |main:XS=answer rxs 1031;XN=LTCPQ,rxn;XT=rxt nocomma;X3=rx3 three;XE=;LS=answer rls 1031;CP=rCP cap [DE];|read=', 'Pg_Card_R_1031');
        OpenCard('M', 1031);
        Check('OBS|open=[rxs@1031][rxn@1031][rxe@1031][rls@1031] runs=rXS e=15 rXN e=15 rXT e=15 rX3 e=15 rXE e=15 rXS r=1 rXN r=1 rXT r=1 rX3 r=1 rXE r=1 |main:XS=answer rxs 1031;XN=LTCPQ,rxn;XT=rxt nocomma;X3=rx3 three;XE=;LS=answer rls 1031;CP=rCP cap [DE];|read=', 'Pg_Card_M_1031');
    end;

    [Test]
    [HandlerFunctions('RdCardPH')]
    procedure CardWithPartsPage_Open_CaptionClassByWay_Lang1033()
    begin
        OpenCardP('V', 1033);
        Check('OBS|open=[rxs@1033][rxn@1033][rxe@1033][rls@1033][pxs@1033][pxn@1033][pxe@1033][pls@1033] runs=rXS e=13 rXN e=13 rXT e=13 rX3 e=13 rXE e=13 pXS e=25 pXN e=25 pXT e=25 pX3 e=25 pXE e=25 rXS r=1 rXN r=1 rXT r=1 rX3 r=1 rXE r=1 pXS r=2 pXN r=2 pXT r=2 pX3 r=2 pXE r=2 |main:XS=answer rxs 1033;XN=LTCPQ,rxn;XT=rxt nocomma;X3=rx3 three;XE=;LS=answer rls 1033;CP=rCP cap;|lines:XS=answer pxs 1033;XN=LTCPQ,pxn;XT=pxt nocomma;X3=px3 three;XE=;LS=answer pls 1033;CP=pCP cap;|fact:XS=answer pxs 1033;XN=LTCPQ,pxn;XT=pxt nocomma;X3=px3 three;XE=;LS=answer pls 1033;CP=pCP cap;|read=', 'Pg_CardP_V_1033');
        OpenCardP('E', 1033);
        Check('OBS|open=[rxs@1033][rxn@1033][rxe@1033][rls@1033][pxs@1033][pxn@1033][pxe@1033][pls@1033] runs=rXS e=13 rXN e=13 rXT e=13 rX3 e=13 rXE e=13 pXS e=25 pXN e=25 pXT e=25 pX3 e=25 pXE e=25 rXS r=1 rXN r=1 rXT r=1 rX3 r=1 rXE r=1 pXS r=2 pXN r=2 pXT r=2 pX3 r=2 pXE r=2 |main:XS=answer rxs 1033;XN=LTCPQ,rxn;XT=rxt nocomma;X3=rx3 three;XE=;LS=answer rls 1033;CP=rCP cap;|lines:XS=answer pxs 1033;XN=LTCPQ,pxn;XT=pxt nocomma;X3=px3 three;XE=;LS=answer pls 1033;CP=pCP cap;|fact:XS=answer pxs 1033;XN=LTCPQ,pxn;XT=pxt nocomma;X3=px3 three;XE=;LS=answer pls 1033;CP=pCP cap;|read=', 'Pg_CardP_E_1033');
        OpenCardP('N', 1033);
        Check('OBS|open=[rxs@1033][rxn@1033][rxe@1033][rls@1033][pxs@1033][pxn@1033][pxe@1033][pls@1033] runs=rXS e=14 rXN e=14 rXT e=14 rX3 e=14 rXE e=14 pXS e=31 pXN e=31 pXT e=31 pX3 e=31 pXE e=31 |main:XS=answer rxs 1033;XN=LTCPQ,rxn;XT=rxt nocomma;X3=rx3 three;XE=;LS=answer rls 1033;CP=rCP cap;|lines:XS=answer pxs 1033;XN=LTCPQ,pxn;XT=pxt nocomma;X3=px3 three;XE=;LS=answer pls 1033;CP=pCP cap;|fact:XS=answer pxs 1033;XN=LTCPQ,pxn;XT=pxt nocomma;X3=px3 three;XE=;LS=answer pls 1033;CP=pCP cap;|read=rXS e=2 rXN e=2 rXT e=2 rX3 e=2 rXE e=2 pXS e=6 pXN e=6 pXT e=6 pX3 e=6 pXE e=6', 'Pg_CardP_N_1033');
        OpenCardP('T', 1033);
        Check('OBS|open=[rxs@1033][rxn@1033][rxe@1033][rls@1033][pxs@1033][pxn@1033][pxe@1033][pls@1033] runs=rXS e=14 rXN e=14 rXT e=14 rX3 e=14 rXE e=14 pXS e=25 pXN e=25 pXT e=25 pX3 e=25 pXE e=25 rXS r=1 rXN r=1 rXT r=1 rX3 r=1 rXE r=1 pXS r=2 pXN r=2 pXT r=2 pX3 r=2 pXE r=2 |main:XS=answer rxs 1033;XN=LTCPQ,rxn;XT=rxt nocomma;X3=rx3 three;XE=;LS=answer rls 1033;CP=rCP cap;|lines:XS=answer pxs 1033;XN=LTCPQ,pxn;XT=pxt nocomma;X3=px3 three;XE=;LS=answer pls 1033;CP=pCP cap;|fact:XS=answer pxs 1033;XN=LTCPQ,pxn;XT=pxt nocomma;X3=px3 three;XE=;LS=answer pls 1033;CP=pCP cap;|read=', 'Pg_CardP_T_1033');
        OpenCardP('R', 1033);
        Check('OBS|open=[rxs@1033][rxn@1033][rxe@1033][rls@1033][pxs@1033][pxn@1033][pxe@1033][pls@1033] runs=rXS e=13 rXN e=13 rXT e=13 rX3 e=13 rXE e=13 rXS r=2 rXN r=2 rXT r=2 rX3 r=2 rXE r=2 pXS e=25 pXN e=25 pXT e=25 pX3 e=25 pXE e=25 pXS r=2 pXN r=2 pXT r=2 pX3 r=2 pXE r=2 |main:XS=answer rxs 1033;XN=LTCPQ,rxn;XT=rxt nocomma;X3=rx3 three;XE=;LS=answer rls 1033;CP=rCP cap;|lines:XS=answer pxs 1033;XN=LTCPQ,pxn;XT=pxt nocomma;X3=px3 three;XE=;LS=answer pls 1033;CP=pCP cap;|fact:XS=answer pxs 1033;XN=LTCPQ,pxn;XT=pxt nocomma;X3=px3 three;XE=;LS=answer pls 1033;CP=pCP cap;|read=', 'Pg_CardP_R_1033');
        OpenCardP('M', 1033);
        Check('OBS|open=[rxs@1033][rxn@1033][rxe@1033][rls@1033][pxs@1033][pxn@1033][pxe@1033][pls@1033] runs=rXS e=15 rXN e=15 rXT e=15 rX3 e=15 rXE e=15 pXS e=25 pXN e=25 pXT e=25 pX3 e=25 pXE e=25 rXS r=1 rXN r=1 rXT r=1 rX3 r=1 rXE r=1 pXS r=2 pXN r=2 pXT r=2 pX3 r=2 pXE r=2 |main:XS=answer rxs 1033;XN=LTCPQ,rxn;XT=rxt nocomma;X3=rx3 three;XE=;LS=answer rls 1033;CP=rCP cap;|lines:XS=answer pxs 1033;XN=LTCPQ,pxn;XT=pxt nocomma;X3=px3 three;XE=;LS=answer pls 1033;CP=pCP cap;|fact:XS=answer pxs 1033;XN=LTCPQ,pxn;XT=pxt nocomma;X3=px3 three;XE=;LS=answer pls 1033;CP=pCP cap;|read=', 'Pg_CardP_M_1033');
    end;

    [Test]
    [HandlerFunctions('RdCardPH')]
    procedure CardWithPartsPage_Open_CaptionClassByWay_Lang1031()
    begin
        OpenCardP('V', 1031);
        Check('OBS|open=[rxs@1031][rxn@1031][rxe@1031][rls@1031][pxs@1031][pxn@1031][pxe@1031][pls@1031] runs=rXS e=13 rXN e=13 rXT e=13 rX3 e=13 rXE e=13 pXS e=25 pXN e=25 pXT e=25 pX3 e=25 pXE e=25 rXS r=1 rXN r=1 rXT r=1 rX3 r=1 rXE r=1 pXS r=2 pXN r=2 pXT r=2 pX3 r=2 pXE r=2 |main:XS=answer rxs 1031;XN=LTCPQ,rxn;XT=rxt nocomma;X3=rx3 three;XE=;LS=answer rls 1031;CP=rCP cap [DE];|lines:XS=answer pxs 1031;XN=LTCPQ,pxn;XT=pxt nocomma;X3=px3 three;XE=;LS=answer pls 1031;CP=pCP cap [DE];|fact:XS=answer pxs 1031;XN=LTCPQ,pxn;XT=pxt nocomma;X3=px3 three;XE=;LS=answer pls 1031;CP=pCP cap [DE];|read=', 'Pg_CardP_V_1031');
        OpenCardP('E', 1031);
        Check('OBS|open=[rxs@1031][rxn@1031][rxe@1031][rls@1031][pxs@1031][pxn@1031][pxe@1031][pls@1031] runs=rXS e=13 rXN e=13 rXT e=13 rX3 e=13 rXE e=13 pXS e=25 pXN e=25 pXT e=25 pX3 e=25 pXE e=25 rXS r=1 rXN r=1 rXT r=1 rX3 r=1 rXE r=1 pXS r=2 pXN r=2 pXT r=2 pX3 r=2 pXE r=2 |main:XS=answer rxs 1031;XN=LTCPQ,rxn;XT=rxt nocomma;X3=rx3 three;XE=;LS=answer rls 1031;CP=rCP cap [DE];|lines:XS=answer pxs 1031;XN=LTCPQ,pxn;XT=pxt nocomma;X3=px3 three;XE=;LS=answer pls 1031;CP=pCP cap [DE];|fact:XS=answer pxs 1031;XN=LTCPQ,pxn;XT=pxt nocomma;X3=px3 three;XE=;LS=answer pls 1031;CP=pCP cap [DE];|read=', 'Pg_CardP_E_1031');
        OpenCardP('N', 1031);
        Check('OBS|open=[rxs@1031][rxn@1031][rxe@1031][rls@1031][pxs@1031][pxn@1031][pxe@1031][pls@1031] runs=rXS e=14 rXN e=14 rXT e=14 rX3 e=14 rXE e=14 pXS e=31 pXN e=31 pXT e=31 pX3 e=31 pXE e=31 |main:XS=answer rxs 1031;XN=LTCPQ,rxn;XT=rxt nocomma;X3=rx3 three;XE=;LS=answer rls 1031;CP=rCP cap [DE];|lines:XS=answer pxs 1031;XN=LTCPQ,pxn;XT=pxt nocomma;X3=px3 three;XE=;LS=answer pls 1031;CP=pCP cap [DE];|fact:XS=answer pxs 1031;XN=LTCPQ,pxn;XT=pxt nocomma;X3=px3 three;XE=;LS=answer pls 1031;CP=pCP cap [DE];|read=rXS e=2 rXN e=2 rXT e=2 rX3 e=2 rXE e=2 pXS e=6 pXN e=6 pXT e=6 pX3 e=6 pXE e=6', 'Pg_CardP_N_1031');
        OpenCardP('T', 1031);
        Check('OBS|open=[rxs@1031][rxn@1031][rxe@1031][rls@1031][pxs@1031][pxn@1031][pxe@1031][pls@1031] runs=rXS e=14 rXN e=14 rXT e=14 rX3 e=14 rXE e=14 pXS e=25 pXN e=25 pXT e=25 pX3 e=25 pXE e=25 rXS r=1 rXN r=1 rXT r=1 rX3 r=1 rXE r=1 pXS r=2 pXN r=2 pXT r=2 pX3 r=2 pXE r=2 |main:XS=answer rxs 1031;XN=LTCPQ,rxn;XT=rxt nocomma;X3=rx3 three;XE=;LS=answer rls 1031;CP=rCP cap [DE];|lines:XS=answer pxs 1031;XN=LTCPQ,pxn;XT=pxt nocomma;X3=px3 three;XE=;LS=answer pls 1031;CP=pCP cap [DE];|fact:XS=answer pxs 1031;XN=LTCPQ,pxn;XT=pxt nocomma;X3=px3 three;XE=;LS=answer pls 1031;CP=pCP cap [DE];|read=', 'Pg_CardP_T_1031');
        OpenCardP('R', 1031);
        Check('OBS|open=[rxs@1031][rxn@1031][rxe@1031][rls@1031][pxs@1031][pxn@1031][pxe@1031][pls@1031] runs=rXS e=13 rXN e=13 rXT e=13 rX3 e=13 rXE e=13 rXS r=2 rXN r=2 rXT r=2 rX3 r=2 rXE r=2 pXS e=25 pXN e=25 pXT e=25 pX3 e=25 pXE e=25 pXS r=2 pXN r=2 pXT r=2 pX3 r=2 pXE r=2 |main:XS=answer rxs 1031;XN=LTCPQ,rxn;XT=rxt nocomma;X3=rx3 three;XE=;LS=answer rls 1031;CP=rCP cap [DE];|lines:XS=answer pxs 1031;XN=LTCPQ,pxn;XT=pxt nocomma;X3=px3 three;XE=;LS=answer pls 1031;CP=pCP cap [DE];|fact:XS=answer pxs 1031;XN=LTCPQ,pxn;XT=pxt nocomma;X3=px3 three;XE=;LS=answer pls 1031;CP=pCP cap [DE];|read=', 'Pg_CardP_R_1031');
        OpenCardP('M', 1031);
        Check('OBS|open=[rxs@1031][rxn@1031][rxe@1031][rls@1031][pxs@1031][pxn@1031][pxe@1031][pls@1031] runs=rXS e=15 rXN e=15 rXT e=15 rX3 e=15 rXE e=15 pXS e=25 pXN e=25 pXT e=25 pX3 e=25 pXE e=25 rXS r=1 rXN r=1 rXT r=1 rX3 r=1 rXE r=1 pXS r=2 pXN r=2 pXT r=2 pX3 r=2 pXE r=2 |main:XS=answer rxs 1031;XN=LTCPQ,rxn;XT=rxt nocomma;X3=rx3 three;XE=;LS=answer rls 1031;CP=rCP cap [DE];|lines:XS=answer pxs 1031;XN=LTCPQ,pxn;XT=pxt nocomma;X3=px3 three;XE=;LS=answer pls 1031;CP=pCP cap [DE];|fact:XS=answer pxs 1031;XN=LTCPQ,pxn;XT=pxt nocomma;X3=px3 three;XE=;LS=answer pls 1031;CP=pCP cap [DE];|read=', 'Pg_CardP_M_1031');
    end;

    [Test]
    [HandlerFunctions('RdListPartH')]
    procedure ListPartPage_Open_CaptionClassByWay_EmptyTable()
    begin
        EmptyTable := true;
        OpenListPart('V', 1033);
        Check('OBS|open=[pxs@1033][pxn@1033][pxe@1033][pls@1033] runs=pXS e=13 pXN e=13 pXT e=13 pX3 e=13 pXE e=13 |main:XS=answer pxs 1033;XN=LTCPQ,pxn;XT=pxt nocomma;X3=px3 three;XE=;LS=answer pls 1033;CP=pCP cap;|read=', 'Pg_ListPart_V_1033_Empty');
        OpenListPart('E', 1033);
        Check('OBS|open=[pxs@1033][pxn@1033][pxe@1033][pls@1033] runs=pXS e=15 pXN e=15 pXT e=15 pX3 e=15 pXE e=15 |main:XS=answer pxs 1033;XN=LTCPQ,pxn;XT=pxt nocomma;X3=px3 three;XE=;LS=answer pls 1033;CP=pCP cap;|read=', 'Pg_ListPart_E_1033_Empty');
        OpenListPart('N', 1033);
        Check('OBS|open=[pxs@1033][pxn@1033][pxe@1033][pls@1033] runs=pXS e=13 pXN e=13 pXT e=13 pX3 e=13 pXE e=13 |main:XS=answer pxs 1033;XN=LTCPQ,pxn;XT=pxt nocomma;X3=px3 three;XE=;LS=answer pls 1033;CP=pCP cap;|read=', 'Pg_ListPart_N_1033_Empty');
        OpenListPart('T', 1033);
        Check('OBS|open=[pxs@1033][pxn@1033][pxe@1033][pls@1033] runs=pXS e=16 pXN e=16 pXT e=16 pX3 e=16 pXE e=16 |main:XS=answer pxs 1033;XN=LTCPQ,pxn;XT=pxt nocomma;X3=px3 three;XE=;LS=answer pls 1033;CP=pCP cap;|read=', 'Pg_ListPart_T_1033_Empty');
        OpenListPart('M', 1033);
        Check('OBS|open=[pxs@1033][pxn@1033][pxe@1033][pls@1033] runs=pXS e=17 pXN e=17 pXT e=17 pX3 e=17 pXE e=17 |main:XS=answer pxs 1033;XN=LTCPQ,pxn;XT=pxt nocomma;X3=px3 three;XE=;LS=answer pls 1033;CP=pCP cap;|read=', 'Pg_ListPart_M_1033_Empty');
    end;

    [Test]
    [HandlerFunctions('RdCardPartH')]
    procedure CardPartPage_Open_CaptionClassByWay_EmptyTable()
    begin
        EmptyTable := true;
        OpenCardPart('V', 1033);
        Check('OBS|open=[pxs@1033][pxn@1033][pxe@1033][pls@1033] runs=pXS e=13 pXN e=13 pXT e=13 pX3 e=13 pXE e=13 |main:XS=answer pxs 1033;XN=LTCPQ,pxn;XT=pxt nocomma;X3=px3 three;XE=;LS=answer pls 1033;CP=pCP cap;|read=', 'Pg_CardPart_V_1033_Empty');
        OpenCardPart('E', 1033);
        Check('OBS|open=[pxs@1033][pxn@1033][pxe@1033][pls@1033] runs=pXS e=14 pXN e=14 pXT e=14 pX3 e=14 pXE e=14 |main:XS=answer pxs 1033;XN=LTCPQ,pxn;XT=pxt nocomma;X3=px3 three;XE=;LS=answer pls 1033;CP=pCP cap;|read=', 'Pg_CardPart_E_1033_Empty');
        OpenCardPart('N', 1033);
        Check('OBS|open=[pxs@1033][pxn@1033][pxe@1033][pls@1033] runs=pXS e=13 pXN e=13 pXT e=13 pX3 e=13 pXE e=13 |main:XS=answer pxs 1033;XN=LTCPQ,pxn;XT=pxt nocomma;X3=px3 three;XE=;LS=answer pls 1033;CP=pCP cap;|read=', 'Pg_CardPart_N_1033_Empty');
        OpenCardPart('T', 1033);
        Check('OBS|open=[pxs@1033][pxn@1033][pxe@1033][pls@1033] runs=pXS e=15 pXN e=15 pXT e=15 pX3 e=15 pXE e=15 |main:XS=answer pxs 1033;XN=LTCPQ,pxn;XT=pxt nocomma;X3=px3 three;XE=;LS=answer pls 1033;CP=pCP cap;|read=', 'Pg_CardPart_T_1033_Empty');
        OpenCardPart('M', 1033);
        Check('OBS|open=[pxs@1033][pxn@1033][pxe@1033][pls@1033] runs=pXS e=16 pXN e=16 pXT e=16 pX3 e=16 pXE e=16 |main:XS=answer pxs 1033;XN=LTCPQ,pxn;XT=pxt nocomma;X3=px3 three;XE=;LS=answer pls 1033;CP=pCP cap;|read=', 'Pg_CardPart_M_1033_Empty');
    end;

    [Test]
    [HandlerFunctions('RdCardH')]
    procedure CardPage_Open_CaptionClassByWay_EmptyTable()
    begin
        EmptyTable := true;
        OpenCard('V', 1033);
        Check('OBS|open=[rxs@1033][rxn@1033][rxe@1033][rls@1033] runs=rXS e=14 rXN e=14 rXT e=14 rX3 e=14 rXE e=14 |main:XS=answer rxs 1033;XN=LTCPQ,rxn;XT=rxt nocomma;X3=rx3 three;XE=;LS=answer rls 1033;CP=rCP cap;|read=', 'Pg_Card_V_1033_Empty');
        OpenCard('E', 1033);
        Check('OBS|open=[rxs@1033][rxn@1033][rxe@1033][rls@1033] runs=rXS e=15 rXN e=15 rXT e=15 rX3 e=15 rXE e=15 |main:XS=answer rxs 1033;XN=LTCPQ,rxn;XT=rxt nocomma;X3=rx3 three;XE=;LS=answer rls 1033;CP=rCP cap;|read=', 'Pg_Card_E_1033_Empty');
        OpenCard('N', 1033);
        Check('OBS|open=[rxs@1033][rxn@1033][rxe@1033][rls@1033] runs=rXS e=14 rXN e=14 rXT e=14 rX3 e=14 rXE e=14 |main:XS=answer rxs 1033;XN=LTCPQ,rxn;XT=rxt nocomma;X3=rx3 three;XE=;LS=answer rls 1033;CP=rCP cap;|read=', 'Pg_Card_N_1033_Empty');
        OpenCard('T', 1033);
        Check('OBS|open=[rxs@1033][rxn@1033][rxe@1033][rls@1033] runs=rXS e=16 rXN e=16 rXT e=16 rX3 e=16 rXE e=16 |main:XS=answer rxs 1033;XN=LTCPQ,rxn;XT=rxt nocomma;X3=rx3 three;XE=;LS=answer rls 1033;CP=rCP cap;|read=', 'Pg_Card_T_1033_Empty');
        OpenCard('M', 1033);
        Check('OBS|open=[rxs@1033][rxn@1033][rxe@1033][rls@1033] runs=rXS e=17 rXN e=17 rXT e=17 rX3 e=17 rXE e=17 |main:XS=answer rxs 1033;XN=LTCPQ,rxn;XT=rxt nocomma;X3=rx3 three;XE=;LS=answer rls 1033;CP=rCP cap;|read=', 'Pg_Card_M_1033_Empty');
    end;

    [Test]
    [HandlerFunctions('RdCardPH')]
    procedure CardWithPartsPage_Open_CaptionClassByWay_EmptyTable()
    begin
        EmptyTable := true;
        OpenCardP('V', 1033);
        Check('OBS|open=[rxs@1033][rxn@1033][rxe@1033][rls@1033][pxs@1033][pxn@1033][pxe@1033][pls@1033] runs=rXS e=14 rXN e=14 rXT e=14 rX3 e=14 rXE e=14 pXS e=27 pXN e=27 pXT e=27 pX3 e=27 pXE e=27 |main:XS=answer rxs 1033;XN=LTCPQ,rxn;XT=rxt nocomma;X3=rx3 three;XE=;LS=answer rls 1033;CP=rCP cap;|lines:XS=answer pxs 1033;XN=LTCPQ,pxn;XT=pxt nocomma;X3=px3 three;XE=;LS=answer pls 1033;CP=pCP cap;|fact:XS=answer pxs 1033;XN=LTCPQ,pxn;XT=pxt nocomma;X3=px3 three;XE=;LS=answer pls 1033;CP=pCP cap;|read=', 'Pg_CardP_V_1033_Empty');
        OpenCardP('E', 1033);
        Check('OBS|open=[rxs@1033][rxn@1033][rxe@1033][rls@1033][pxs@1033][pxn@1033][pxe@1033][pls@1033] runs=rXS e=15 rXN e=15 rXT e=15 rX3 e=15 rXE e=15 pXS e=29 pXN e=29 pXT e=29 pX3 e=29 pXE e=29 |main:XS=answer rxs 1033;XN=LTCPQ,rxn;XT=rxt nocomma;X3=rx3 three;XE=;LS=answer rls 1033;CP=rCP cap;|lines:XS=answer pxs 1033;XN=LTCPQ,pxn;XT=pxt nocomma;X3=px3 three;XE=;LS=answer pls 1033;CP=pCP cap;|fact:XS=answer pxs 1033;XN=LTCPQ,pxn;XT=pxt nocomma;X3=px3 three;XE=;LS=answer pls 1033;CP=pCP cap;|read=', 'Pg_CardP_E_1033_Empty');
        OpenCardP('N', 1033);
        Check('OBS|open=[rxs@1033][rxn@1033][rxe@1033][rls@1033][pxs@1033][pxn@1033][pxe@1033][pls@1033] runs=rXS e=14 rXN e=14 rXT e=14 rX3 e=14 rXE e=14 pXS e=31 pXN e=31 pXT e=31 pX3 e=31 pXE e=31 |main:XS=answer rxs 1033;XN=LTCPQ,rxn;XT=rxt nocomma;X3=rx3 three;XE=;LS=answer rls 1033;CP=rCP cap;|lines:XS=answer pxs 1033;XN=LTCPQ,pxn;XT=pxt nocomma;X3=px3 three;XE=;LS=answer pls 1033;CP=pCP cap;|fact:XS=answer pxs 1033;XN=LTCPQ,pxn;XT=pxt nocomma;X3=px3 three;XE=;LS=answer pls 1033;CP=pCP cap;|read=rXS e=2 rXN e=2 rXT e=2 rX3 e=2 rXE e=2 pXS e=6 pXN e=6 pXT e=6 pX3 e=6 pXE e=6', 'Pg_CardP_N_1033_Empty');
        OpenCardP('T', 1033);
        Check('OBS|open=[rxs@1033][rxn@1033][rxe@1033][rls@1033][pxs@1033][pxn@1033][pxe@1033][pls@1033] runs=rXS e=16 rXN e=16 rXT e=16 rX3 e=16 rXE e=16 pXS e=29 pXN e=29 pXT e=29 pX3 e=29 pXE e=29 |main:XS=answer rxs 1033;XN=LTCPQ,rxn;XT=rxt nocomma;X3=rx3 three;XE=;LS=answer rls 1033;CP=rCP cap;|lines:XS=answer pxs 1033;XN=LTCPQ,pxn;XT=pxt nocomma;X3=px3 three;XE=;LS=answer pls 1033;CP=pCP cap;|fact:XS=answer pxs 1033;XN=LTCPQ,pxn;XT=pxt nocomma;X3=px3 three;XE=;LS=answer pls 1033;CP=pCP cap;|read=', 'Pg_CardP_T_1033_Empty');
        OpenCardP('M', 1033);
        Check('OBS|open=[rxs@1033][rxn@1033][rxe@1033][rls@1033][pxs@1033][pxn@1033][pxe@1033][pls@1033] runs=rXS e=17 rXN e=17 rXT e=17 rX3 e=17 rXE e=17 pXS e=29 pXN e=29 pXT e=29 pX3 e=29 pXE e=29 |main:XS=answer rxs 1033;XN=LTCPQ,rxn;XT=rxt nocomma;X3=rx3 three;XE=;LS=answer rls 1033;CP=rCP cap;|lines:XS=answer pxs 1033;XN=LTCPQ,pxn;XT=pxt nocomma;X3=px3 three;XE=;LS=answer pls 1033;CP=pCP cap;|fact:XS=answer pxs 1033;XN=LTCPQ,pxn;XT=pxt nocomma;X3=px3 three;XE=;LS=answer pls 1033;CP=pCP cap;|read=', 'Pg_CardP_M_1033_Empty');
    end;

    local procedure OpenListPart(Way: Text; L: Integer)
    var
        P: TestPage "LT CapPg ListPart";
        R: Record "LT CapPg Line";
    begin
        Init();
        GlobalLanguage(L);
        case Way of
            'V':
                begin
                    P.OpenView();
                    RdListPart(P);
                    P.Close();
                end;
            'E':
                begin
                    P.OpenEdit();
                    RdListPart(P);
                    P.Close();
                end;
            'N':
                begin
                    P.OpenNew();
                    RdListPart(P);
                    P.Close();
                end;
            'T':
                begin
                    P.Trap();
                    Page.Run(Page::"LT CapPg ListPart");
                    RdListPart(P);
                    P.Close();
                end;
            'R':
                begin
                    R.FindFirst();
                    P.Trap();
                    Page.Run(Page::"LT CapPg ListPart", R);
                    RdListPart(P);
                    P.Close();
                end;
            'M':
                begin
                    Page.RunModal(Page::"LT CapPg ListPart");
                end;
        end;
        GlobalLanguage(1033);
    end;

    [ModalPageHandler]
    procedure RdListPartH(var P: TestPage "LT CapPg ListPart")
    begin
        RdListPart(P);
    end;

    local procedure RdListPart(var P: TestPage "LT CapPg ListPart")
    begin
        Out += '|open=' + Log.Take() + ' runs=' + Log.TakeRuns();
        Out += '|main:XS=' + P.XS.Caption() + ';' + 'XN=' + P.XN.Caption() + ';' + 'XT=' + P.XT.Caption() + ';' + 'X3=' + P.X3.Caption() + ';' + 'XE=' + P.XE.Caption() + ';' + 'LS=' + P.LS.Caption() + ';' + 'CP=' + P.CP.Caption() + ';';
        Out += '|read=' + Log.Take() + Log.TakeRuns();
    end;

    local procedure OpenCardPart(Way: Text; L: Integer)
    var
        P: TestPage "LT CapPg CardPart";
        R: Record "LT CapPg Line";
    begin
        Init();
        GlobalLanguage(L);
        case Way of
            'V':
                begin
                    P.OpenView();
                    RdCardPart(P);
                    P.Close();
                end;
            'E':
                begin
                    P.OpenEdit();
                    RdCardPart(P);
                    P.Close();
                end;
            'N':
                begin
                    P.OpenNew();
                    RdCardPart(P);
                    P.Close();
                end;
            'T':
                begin
                    P.Trap();
                    Page.Run(Page::"LT CapPg CardPart");
                    RdCardPart(P);
                    P.Close();
                end;
            'R':
                begin
                    R.FindFirst();
                    P.Trap();
                    Page.Run(Page::"LT CapPg CardPart", R);
                    RdCardPart(P);
                    P.Close();
                end;
            'M':
                begin
                    Page.RunModal(Page::"LT CapPg CardPart");
                end;
        end;
        GlobalLanguage(1033);
    end;

    [ModalPageHandler]
    procedure RdCardPartH(var P: TestPage "LT CapPg CardPart")
    begin
        RdCardPart(P);
    end;

    local procedure RdCardPart(var P: TestPage "LT CapPg CardPart")
    begin
        Out += '|open=' + Log.Take() + ' runs=' + Log.TakeRuns();
        Out += '|main:XS=' + P.XS.Caption() + ';' + 'XN=' + P.XN.Caption() + ';' + 'XT=' + P.XT.Caption() + ';' + 'X3=' + P.X3.Caption() + ';' + 'XE=' + P.XE.Caption() + ';' + 'LS=' + P.LS.Caption() + ';' + 'CP=' + P.CP.Caption() + ';';
        Out += '|read=' + Log.Take() + Log.TakeRuns();
    end;

    local procedure OpenCard(Way: Text; L: Integer)
    var
        P: TestPage "LT CapPg Card";
        R: Record "LT CapPg Row";
    begin
        Init();
        GlobalLanguage(L);
        case Way of
            'V':
                begin
                    P.OpenView();
                    RdCard(P);
                    P.Close();
                end;
            'E':
                begin
                    P.OpenEdit();
                    RdCard(P);
                    P.Close();
                end;
            'N':
                begin
                    P.OpenNew();
                    RdCard(P);
                    P.Close();
                end;
            'T':
                begin
                    P.Trap();
                    Page.Run(Page::"LT CapPg Card");
                    RdCard(P);
                    P.Close();
                end;
            'R':
                begin
                    R.FindFirst();
                    P.Trap();
                    Page.Run(Page::"LT CapPg Card", R);
                    RdCard(P);
                    P.Close();
                end;
            'M':
                begin
                    Page.RunModal(Page::"LT CapPg Card");
                end;
        end;
        GlobalLanguage(1033);
    end;

    [ModalPageHandler]
    procedure RdCardH(var P: TestPage "LT CapPg Card")
    begin
        RdCard(P);
    end;

    local procedure RdCard(var P: TestPage "LT CapPg Card")
    begin
        Out += '|open=' + Log.Take() + ' runs=' + Log.TakeRuns();
        Out += '|main:XS=' + P.XS.Caption() + ';' + 'XN=' + P.XN.Caption() + ';' + 'XT=' + P.XT.Caption() + ';' + 'X3=' + P.X3.Caption() + ';' + 'XE=' + P.XE.Caption() + ';' + 'LS=' + P.LS.Caption() + ';' + 'CP=' + P.CP.Caption() + ';';
        Out += '|read=' + Log.Take() + Log.TakeRuns();
    end;

    local procedure OpenCardP(Way: Text; L: Integer)
    var
        P: TestPage "LT CapPg CardP";
        R: Record "LT CapPg Row";
    begin
        Init();
        GlobalLanguage(L);
        case Way of
            'V':
                begin
                    P.OpenView();
                    RdCardP(P);
                    P.Close();
                end;
            'E':
                begin
                    P.OpenEdit();
                    RdCardP(P);
                    P.Close();
                end;
            'N':
                begin
                    P.OpenNew();
                    RdCardP(P);
                    P.Close();
                end;
            'T':
                begin
                    P.Trap();
                    Page.Run(Page::"LT CapPg CardP");
                    RdCardP(P);
                    P.Close();
                end;
            'R':
                begin
                    R.FindFirst();
                    P.Trap();
                    Page.Run(Page::"LT CapPg CardP", R);
                    RdCardP(P);
                    P.Close();
                end;
            'M':
                begin
                    Page.RunModal(Page::"LT CapPg CardP");
                end;
        end;
        GlobalLanguage(1033);
    end;

    [ModalPageHandler]
    procedure RdCardPH(var P: TestPage "LT CapPg CardP")
    begin
        RdCardP(P);
    end;

    local procedure RdCardP(var P: TestPage "LT CapPg CardP")
    begin
        Out += '|open=' + Log.Take() + ' runs=' + Log.TakeRuns();
        Out += '|main:XS=' + P.XS.Caption() + ';' + 'XN=' + P.XN.Caption() + ';' + 'XT=' + P.XT.Caption() + ';' + 'X3=' + P.X3.Caption() + ';' + 'XE=' + P.XE.Caption() + ';' + 'LS=' + P.LS.Caption() + ';' + 'CP=' + P.CP.Caption() + ';';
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
