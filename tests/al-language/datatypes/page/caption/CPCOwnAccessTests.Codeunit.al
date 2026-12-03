// BC Documentation: https://learn.microsoft.com/dynamics365/business-central/dev-itpro/developer/methods-auto/page/page-caption-method
// Scope: in-scope (Cloud-compatible)
// Fixtures used: Probe Observer (codeunit 69160); pages 75413 to 75415, codeunit 75411 (tests)
// Probe: the same cells as CurrPageCaptionOwnPublic.al on pages whose own Caption(): Text is local, protected or internal (al-runner 8193, 8444, PR 8439).
// Every page has Caption = 'Static'. OnOpenPage reads CurrPage.Caption and CurrPage.Caption() (ReadBefore, ReadBeforeParens), assigns
// CurrPage.Caption := 'Assigned', reads both forms again (ReadAfter, ReadAfterParens) and calls the unqualified Caption() where it returns a
// value (OwnCall) or as a statement. Action CallForm runs CurrPage.Caption('ByCall'), action BareCall runs the unqualified Caption('Bare');
// each then reads CurrPage.Caption. Called records the calls of the own procedure. The test reads TestPage.Caption and the stored values.
// Compile facts (alc 16, 17, 18 and 30): a read of CurrPage.Caption or CurrPage.Caption() is Text whatever the own procedure returns
// (must-not-compile 3211, 3212); CurrPage.Caption := 'Assigned' compiles beside every own Caption shape, also beside Caption(): Integer;
// the bare Caption := 'X' beside an own parameterless Caption is AL0129 (3210); an unqualified Caption() calls the own procedure (3213, 3214),
// and so does P.Caption() on a Page variable (3215).
// Measured on BC 29.0 (Windows container, local observation; corpus CI measures 27.5, 28.5 and 29.0 on Linux):
// - CurrPage.Caption and CurrPage.Caption() read the platform caption beside every own Caption shape ('Static' before the assignment,
//   'Assigned' after it); they never call the own procedure (Called stays empty, OwnCall is unchanged).
// - CurrPage.Caption := 'Assigned' sets the platform caption (TestPage.Caption 'Assigned') beside every own Caption shape, also beside
//   Caption(): Integer and Caption(NewCaption: Text); the own procedure does not run.
// - CurrPage.Caption('ByCall') and the unqualified Caption('Bare') set the platform caption, also beside Caption(NewCaption: Text): the
//   one-argument call never reaches the own procedure with one Text parameter.
// - The unqualified Caption() calls the own procedure when there is one ('Own', '5', Called 'own;'), whatever its access (public, local,
//   protected, internal); without one it reads the platform caption ('Assigned').
// - A Page variable: P.Caption() and P.Caption call the own parameterless procedure ('Own', '5', Called 'own;'); P.Caption('Out') is the
//   platform setter (beside Caption(): Text the next P.Caption() is still 'Own'; beside Caption(NewCaption: Text) the own procedure does not
//   run and P.Caption() reads 'Out'); without an own procedure P.Caption() and P.Caption read 'Static'.
// BC versions: 29.0 measured locally (Windows); 27.5, 28.5 and 29.0 through corpus CI

// local object: a page that declares its own procedure named Caption (local procedure Caption(): Text).
page 75413 "CPC Own Local Text"
{
    PageType = Card;
    Caption = 'Static';
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            field(ReadBefore; ReadBefore) { ApplicationArea = All; }
            field(ReadBeforeParens; ReadBeforeParens) { ApplicationArea = All; }
            field(ReadAfter; ReadAfter) { ApplicationArea = All; }
            field(ReadAfterParens; ReadAfterParens) { ApplicationArea = All; }
            field(OwnCall; OwnCall) { ApplicationArea = All; }
            field(Called; Called) { ApplicationArea = All; }
            field(ReadByCall; ReadByCall) { ApplicationArea = All; }
            field(ReadBare; ReadBare) { ApplicationArea = All; }
        }
    }

    actions
    {
        area(Processing)
        {
            action(CallForm)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.Caption('ByCall');
                    ReadByCall := CurrPage.Caption;
                end;
            }
            action(BareCall)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Caption('Bare');
                    ReadBare := CurrPage.Caption;
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        ReadBefore := CurrPage.Caption;
        ReadBeforeParens := CurrPage.Caption();
        CurrPage.Caption := 'Assigned';
        ReadAfter := CurrPage.Caption;
        ReadAfterParens := CurrPage.Caption();
        OwnCall := Caption();
    end;

    var
        ReadBefore: Text;
        ReadBeforeParens: Text;
        ReadAfter: Text;
        ReadAfterParens: Text;
        OwnCall: Text;
        Called: Text;
        ReadByCall: Text;
        ReadBare: Text;

    procedure GetCalled(): Text
    begin
        exit(Called);
    end;

    local procedure Caption(): Text
    begin
        exit('Own');
    end;
}

// local object: a page that declares its own procedure named Caption (protected procedure Caption(): Text).
page 75414 "CPC Own Protected Text"
{
    PageType = Card;
    Caption = 'Static';
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            field(ReadBefore; ReadBefore) { ApplicationArea = All; }
            field(ReadBeforeParens; ReadBeforeParens) { ApplicationArea = All; }
            field(ReadAfter; ReadAfter) { ApplicationArea = All; }
            field(ReadAfterParens; ReadAfterParens) { ApplicationArea = All; }
            field(OwnCall; OwnCall) { ApplicationArea = All; }
            field(Called; Called) { ApplicationArea = All; }
            field(ReadByCall; ReadByCall) { ApplicationArea = All; }
            field(ReadBare; ReadBare) { ApplicationArea = All; }
        }
    }

    actions
    {
        area(Processing)
        {
            action(CallForm)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.Caption('ByCall');
                    ReadByCall := CurrPage.Caption;
                end;
            }
            action(BareCall)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Caption('Bare');
                    ReadBare := CurrPage.Caption;
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        ReadBefore := CurrPage.Caption;
        ReadBeforeParens := CurrPage.Caption();
        CurrPage.Caption := 'Assigned';
        ReadAfter := CurrPage.Caption;
        ReadAfterParens := CurrPage.Caption();
        OwnCall := Caption();
    end;

    var
        ReadBefore: Text;
        ReadBeforeParens: Text;
        ReadAfter: Text;
        ReadAfterParens: Text;
        OwnCall: Text;
        Called: Text;
        ReadByCall: Text;
        ReadBare: Text;

    procedure GetCalled(): Text
    begin
        exit(Called);
    end;

    protected procedure Caption(): Text
    begin
        exit('Own');
    end;
}

// local object: a page that declares its own procedure named Caption (internal procedure Caption(): Text).
page 75415 "CPC Own Internal Text"
{
    PageType = Card;
    Caption = 'Static';
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            field(ReadBefore; ReadBefore) { ApplicationArea = All; }
            field(ReadBeforeParens; ReadBeforeParens) { ApplicationArea = All; }
            field(ReadAfter; ReadAfter) { ApplicationArea = All; }
            field(ReadAfterParens; ReadAfterParens) { ApplicationArea = All; }
            field(OwnCall; OwnCall) { ApplicationArea = All; }
            field(Called; Called) { ApplicationArea = All; }
            field(ReadByCall; ReadByCall) { ApplicationArea = All; }
            field(ReadBare; ReadBare) { ApplicationArea = All; }
        }
    }

    actions
    {
        area(Processing)
        {
            action(CallForm)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.Caption('ByCall');
                    ReadByCall := CurrPage.Caption;
                end;
            }
            action(BareCall)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Caption('Bare');
                    ReadBare := CurrPage.Caption;
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        ReadBefore := CurrPage.Caption;
        ReadBeforeParens := CurrPage.Caption();
        CurrPage.Caption := 'Assigned';
        ReadAfter := CurrPage.Caption;
        ReadAfterParens := CurrPage.Caption();
        OwnCall := Caption();
    end;

    var
        ReadBefore: Text;
        ReadBeforeParens: Text;
        ReadAfter: Text;
        ReadAfterParens: Text;
        OwnCall: Text;
        Called: Text;
        ReadByCall: Text;
        ReadBare: Text;

    procedure GetCalled(): Text
    begin
        exit(Called);
    end;

    internal procedure Caption(): Text
    begin
        exit('Own');
    end;
}

codeunit 75411 "CPC Own Access Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure OwnLocalText_AssignAndRead_Observed()
    var
        Observer: Codeunit "Probe Observer";
        P: TestPage "CPC Own Local Text";
    begin
        P.OpenView();
        Observer.Observe('open: TestPage.Caption', P.Caption());
        Observer.Observe('open: ReadBefore', P.ReadBefore.Value());
        Observer.Observe('open: ReadBeforeParens', P.ReadBeforeParens.Value());
        Observer.Observe('open: ReadAfter', P.ReadAfter.Value());
        Observer.Observe('open: ReadAfterParens', P.ReadAfterParens.Value());
        Observer.Observe('open: OwnCall', P.OwnCall.Value());
        Observer.Observe('open: Called', P.Called.Value());
        P.CallForm.Invoke();
        Observer.Observe('CurrPage.Caption(ByCall): TestPage.Caption', P.Caption());
        Observer.Observe('CurrPage.Caption(ByCall): ReadByCall', P.ReadByCall.Value());
        Observer.Observe('CurrPage.Caption(ByCall): Called', P.Called.Value());
        P.BareCall.Invoke();
        Observer.Observe('Caption(Bare): TestPage.Caption', P.Caption());
        Observer.Observe('Caption(Bare): ReadBare', P.ReadBare.Value());
        Observer.Observe('Caption(Bare): Called', P.Called.Value());
        P.Close();
        Observer.Expect('open: TestPage.Caption', 'Assigned');
        Observer.Expect('open: ReadBefore', 'Static');
        Observer.Expect('open: ReadBeforeParens', 'Static');
        Observer.Expect('open: ReadAfter', 'Assigned');
        Observer.Expect('open: ReadAfterParens', 'Assigned');
        Observer.Expect('open: OwnCall', 'Own');
        Observer.Expect('open: Called', '');
        Observer.Expect('CurrPage.Caption(ByCall): TestPage.Caption', 'ByCall');
        Observer.Expect('CurrPage.Caption(ByCall): ReadByCall', 'ByCall');
        Observer.Expect('CurrPage.Caption(ByCall): Called', '');
        Observer.Expect('Caption(Bare): TestPage.Caption', 'Bare');
        Observer.Expect('Caption(Bare): ReadBare', 'Bare');
        Observer.Expect('Caption(Bare): Called', '');
        Observer.Verify();
    end;

    [Test]
    procedure OwnProtectedText_AssignAndRead_Observed()
    var
        Observer: Codeunit "Probe Observer";
        P: TestPage "CPC Own Protected Text";
    begin
        P.OpenView();
        Observer.Observe('open: TestPage.Caption', P.Caption());
        Observer.Observe('open: ReadBefore', P.ReadBefore.Value());
        Observer.Observe('open: ReadBeforeParens', P.ReadBeforeParens.Value());
        Observer.Observe('open: ReadAfter', P.ReadAfter.Value());
        Observer.Observe('open: ReadAfterParens', P.ReadAfterParens.Value());
        Observer.Observe('open: OwnCall', P.OwnCall.Value());
        Observer.Observe('open: Called', P.Called.Value());
        P.CallForm.Invoke();
        Observer.Observe('CurrPage.Caption(ByCall): TestPage.Caption', P.Caption());
        Observer.Observe('CurrPage.Caption(ByCall): ReadByCall', P.ReadByCall.Value());
        Observer.Observe('CurrPage.Caption(ByCall): Called', P.Called.Value());
        P.BareCall.Invoke();
        Observer.Observe('Caption(Bare): TestPage.Caption', P.Caption());
        Observer.Observe('Caption(Bare): ReadBare', P.ReadBare.Value());
        Observer.Observe('Caption(Bare): Called', P.Called.Value());
        P.Close();
        Observer.Expect('open: TestPage.Caption', 'Assigned');
        Observer.Expect('open: ReadBefore', 'Static');
        Observer.Expect('open: ReadBeforeParens', 'Static');
        Observer.Expect('open: ReadAfter', 'Assigned');
        Observer.Expect('open: ReadAfterParens', 'Assigned');
        Observer.Expect('open: OwnCall', 'Own');
        Observer.Expect('open: Called', '');
        Observer.Expect('CurrPage.Caption(ByCall): TestPage.Caption', 'ByCall');
        Observer.Expect('CurrPage.Caption(ByCall): ReadByCall', 'ByCall');
        Observer.Expect('CurrPage.Caption(ByCall): Called', '');
        Observer.Expect('Caption(Bare): TestPage.Caption', 'Bare');
        Observer.Expect('Caption(Bare): ReadBare', 'Bare');
        Observer.Expect('Caption(Bare): Called', '');
        Observer.Verify();
    end;

    [Test]
    procedure OwnInternalText_AssignAndRead_Observed()
    var
        Observer: Codeunit "Probe Observer";
        P: TestPage "CPC Own Internal Text";
    begin
        P.OpenView();
        Observer.Observe('open: TestPage.Caption', P.Caption());
        Observer.Observe('open: ReadBefore', P.ReadBefore.Value());
        Observer.Observe('open: ReadBeforeParens', P.ReadBeforeParens.Value());
        Observer.Observe('open: ReadAfter', P.ReadAfter.Value());
        Observer.Observe('open: ReadAfterParens', P.ReadAfterParens.Value());
        Observer.Observe('open: OwnCall', P.OwnCall.Value());
        Observer.Observe('open: Called', P.Called.Value());
        P.CallForm.Invoke();
        Observer.Observe('CurrPage.Caption(ByCall): TestPage.Caption', P.Caption());
        Observer.Observe('CurrPage.Caption(ByCall): ReadByCall', P.ReadByCall.Value());
        Observer.Observe('CurrPage.Caption(ByCall): Called', P.Called.Value());
        P.BareCall.Invoke();
        Observer.Observe('Caption(Bare): TestPage.Caption', P.Caption());
        Observer.Observe('Caption(Bare): ReadBare', P.ReadBare.Value());
        Observer.Observe('Caption(Bare): Called', P.Called.Value());
        P.Close();
        Observer.Expect('open: TestPage.Caption', 'Assigned');
        Observer.Expect('open: ReadBefore', 'Static');
        Observer.Expect('open: ReadBeforeParens', 'Static');
        Observer.Expect('open: ReadAfter', 'Assigned');
        Observer.Expect('open: ReadAfterParens', 'Assigned');
        Observer.Expect('open: OwnCall', 'Own');
        Observer.Expect('open: Called', '');
        Observer.Expect('CurrPage.Caption(ByCall): TestPage.Caption', 'ByCall');
        Observer.Expect('CurrPage.Caption(ByCall): ReadByCall', 'ByCall');
        Observer.Expect('CurrPage.Caption(ByCall): Called', '');
        Observer.Expect('Caption(Bare): TestPage.Caption', 'Bare');
        Observer.Expect('Caption(Bare): ReadBare', 'Bare');
        Observer.Expect('Caption(Bare): Called', '');
        Observer.Verify();
    end;

    [Test]
    procedure OwnInternal_PageVariableCall_Observed()
    var
        Observer: Codeunit "Probe Observer";
        OwnInternal: Page "CPC Own Internal Text";
    begin
        Observer.Observe('own internal: Caption()', OwnInternal.Caption());
        Observer.Expect('own internal: Caption()', 'Own');
        Observer.Verify();
    end;

    [Test]
    procedure PageCaption_SetAndRead()
    var
        Fpb: FilterPageBuilder;
    begin
        Fpb.PageCaption := 'My caption';
        Observer.Observe('set', Fpb.PageCaption);
        Fpb.PageCaption := '';
        Observer.Observe('empty', Fpb.PageCaption);
        Fpb.PageCaption := PadStr('', 300, 'c');
        Observer.Observe('long_len', Format(StrLen(Fpb.PageCaption)));
        Fpb.PageCaption := 'Gr' + 'ü' + 'ße';
        Observer.Observe('unicode', Fpb.PageCaption);
        Observer.Expect('set', 'My caption');
        Observer.Expect('empty', 'Filter Page');
        Observer.Expect('long_len', '300');
        Observer.Expect('unicode', 'Grüße');
        Observer.Verify();
    end;

    var
        Observer: Codeunit "Probe Observer";
}
