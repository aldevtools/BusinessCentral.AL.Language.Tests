// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-editable-property
// Scope: in-scope
// Fixtures used: Probe Observer (69160); page 68069 (PartLockAfterHostSteps.al); table 79804 (PartEditableMatrix.al); own table 68006,
//   pages 68073 to 68078 and codeunit 68043 (the tests)
// local object: the host pages differ in one thing each (a CardPart, LookupMode(true) or Rec.Next() in OnOpenPage) and the caller
//   page opens them with a page mode or through a TableRelation; the tests measure what each open does.
// Probe (al-runner pull request 11844): a part locks itself with CurrPage.Editable(false) in OnOpenPage. Each host shows four part
//   controls on such a part. Their Editable: true; false; Rec.Open (false on an empty Rec, true on the row); Status = Open or a flag
//   the action Reopen sets (true on an empty Rec, false on the row). One test per open and control.
//   The value: row= the host row; first= Quantity.Editable() and Free.Editable() (a page variable); next= what Host.Next() answered,
//   then the same two; reopen= the same two after the action Reopen; host= Host.No.Editable() and Host.Editable().
//   Tests: PartOpens_<open>_<control>.
// BC versions: 27, 28, 29

table 68006 "LT PFO Head"
{
    DataClassification = SystemMetadata;
    LookupPageId = "LT PFO Card";

    fields
    {
        field(1; "No."; Code[10]) { Caption = 'No.'; }
        field(2; Open; Boolean) { Caption = 'Open'; }
        field(3; Status; Option) { Caption = 'Status'; OptionMembers = Open,Released; }
        field(4; Ref; Code[10]) { Caption = 'Ref'; TableRelation = "LT PFO Head"; }
    }
    keys { key(PK; "No.") { Clustered = true; } }
}


page 68073 "LT PFO Line Card"
{
    PageType = CardPart;
    SourceTable = "LT PEM Line";
    layout
    {
        area(Content)
        {
            field(Quantity; Rec.Quantity) { ApplicationArea = All; }
            field(Free; FreeValue) { ApplicationArea = All; }
        }
    }

    trigger OnOpenPage()
    begin
        CurrPage.Editable(false);
    end;

    var
        FreeValue: Integer;
}

page 68074 "LT PFO Card"
{
    PageType = Card;
    SourceTable = "LT PFO Head";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(No; Rec."No.") { ApplicationArea = All; }
            part(EdTrue; "LT PLS Lines") { ApplicationArea = All; SubPageLink = Head = field("No."); Editable = true; }
            part(EdFalse; "LT PLS Lines") { ApplicationArea = All; SubPageLink = Head = field("No."); Editable = false; }
            part(EdRowTrue; "LT PLS Lines") { ApplicationArea = All; SubPageLink = Head = field("No."); Editable = Rec.Open; }
            part(EdRowFalse; "LT PLS Lines") { ApplicationArea = All; SubPageLink = Head = field("No."); Editable = (Rec.Status = Rec.Status::Open) or Forced; }
        }
    }
    actions
    {
        area(Processing)
        {
            action(Reopen)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Forced := true;
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        
    end;

    var
        Forced: Boolean;
}

page 68075 "LT PFO CardPart Host"
{
    PageType = Card;
    SourceTable = "LT PFO Head";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(No; Rec."No.") { ApplicationArea = All; }
            part(EdTrue; "LT PFO Line Card") { ApplicationArea = All; SubPageLink = Head = field("No."); Editable = true; }
            part(EdFalse; "LT PFO Line Card") { ApplicationArea = All; SubPageLink = Head = field("No."); Editable = false; }
            part(EdRowTrue; "LT PFO Line Card") { ApplicationArea = All; SubPageLink = Head = field("No."); Editable = Rec.Open; }
            part(EdRowFalse; "LT PFO Line Card") { ApplicationArea = All; SubPageLink = Head = field("No."); Editable = (Rec.Status = Rec.Status::Open) or Forced; }
        }
    }
    actions
    {
        area(Processing)
        {
            action(Reopen)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Forced := true;
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        
    end;

    var
        Forced: Boolean;
}

page 68076 "LT PFO CodeLookup Card"
{
    PageType = Card;
    SourceTable = "LT PFO Head";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(No; Rec."No.") { ApplicationArea = All; }
            part(EdTrue; "LT PLS Lines") { ApplicationArea = All; SubPageLink = Head = field("No."); Editable = true; }
            part(EdFalse; "LT PLS Lines") { ApplicationArea = All; SubPageLink = Head = field("No."); Editable = false; }
            part(EdRowTrue; "LT PLS Lines") { ApplicationArea = All; SubPageLink = Head = field("No."); Editable = Rec.Open; }
            part(EdRowFalse; "LT PLS Lines") { ApplicationArea = All; SubPageLink = Head = field("No."); Editable = (Rec.Status = Rec.Status::Open) or Forced; }
        }
    }
    actions
    {
        area(Processing)
        {
            action(Reopen)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Forced := true;
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        CurrPage.LookupMode(true);
    end;

    var
        Forced: Boolean;
}

page 68077 "LT PFO Moved Card"
{
    PageType = Card;
    SourceTable = "LT PFO Head";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(No; Rec."No.") { ApplicationArea = All; }
            part(EdTrue; "LT PLS Lines") { ApplicationArea = All; SubPageLink = Head = field("No."); Editable = true; }
            part(EdFalse; "LT PLS Lines") { ApplicationArea = All; SubPageLink = Head = field("No."); Editable = false; }
            part(EdRowTrue; "LT PLS Lines") { ApplicationArea = All; SubPageLink = Head = field("No."); Editable = Rec.Open; }
            part(EdRowFalse; "LT PLS Lines") { ApplicationArea = All; SubPageLink = Head = field("No."); Editable = (Rec.Status = Rec.Status::Open) or Forced; }
        }
    }
    actions
    {
        area(Processing)
        {
            action(Reopen)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Forced := true;
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        Rec.Next();
    end;

    var
        Forced: Boolean;
}

page 68078 "LT PFO Caller"
{
    PageType = Card;
    SourceTable = "LT PFO Head";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(No; Rec."No.") { ApplicationArea = All; }
            field(Ref; Rec.Ref) { ApplicationArea = All; }
        }
    }
    actions
    {
        area(Processing)
        {
            action(ViewIt) { ApplicationArea = All; RunObject = page "LT PFO Card"; RunPageMode = View; }
            action(NewIt) { ApplicationArea = All; RunObject = page "LT PFO Card"; RunPageMode = Create; }
        }
    }
}

codeunit 68043 "LT PFO Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Reads: Text;
        Ctl: Text;

    local procedure Initialize(Heads: Integer; Lines: Boolean; NewCtl: Text)
    var
        Head: Record "LT PFO Head";
        Line: Record "LT PEM Line";
        I: Integer;
    begin
        Head.DeleteAll(false);
        Line.DeleteAll(false);
        for I := 1 to Heads do begin
            Head."No." := 'H' + Format(I);
            Head.Open := true;
            Head.Status := Head.Status::Released;
            Head.Insert(false);
            if Lines then begin
                Line."No." := 'L' + Format(I);
                Line.Head := Head."No.";
                Line.Quantity := I;
                Line.Insert(false);
            end;
        end;
        Reads := '';
        Ctl := NewCtl;
    end;

    local procedure YN(Value: Boolean): Text
    begin
        if Value then
            exit('Y');
        exit('N');
    end;

    local procedure Part(var Host: TestPage "LT PFO Card")
    begin
        case Ctl of
            'True':
                Reads += YN(Host.EdTrue.Quantity.Editable()) + YN(Host.EdTrue.Free.Editable());
            'False':
                Reads += YN(Host.EdFalse.Quantity.Editable()) + YN(Host.EdFalse.Free.Editable());
            'RowTrue':
                Reads += YN(Host.EdRowTrue.Quantity.Editable()) + YN(Host.EdRowTrue.Free.Editable());
            'RowFalse':
                Reads += YN(Host.EdRowFalse.Quantity.Editable()) + YN(Host.EdRowFalse.Free.Editable());
        end;
    end;

    local procedure Use(var Host: TestPage "LT PFO Card")
    begin
        Reads += 'row=' + Host.No.Value() + ' first=';
        Part(Host);
        Reads += ' next=' + YN(Host.Next()) + ':';
        Part(Host);
        Host.Reopen.Invoke();
        Reads += ' reopen=';
        Part(Host);
        Reads += ' host=' + YN(Host.No.Editable()) + YN(Host.Editable());
    end;

    [ModalPageHandler]
    procedure Modal(var Host: TestPage "LT PFO Card")
    begin
        Use(Host);
    end;

    [PageHandler]
    procedure Handle(var Host: TestPage "LT PFO Card")
    begin
        Use(Host);
    end;

    local procedure PartCP(var Host: TestPage "LT PFO CardPart Host")
    begin
        case Ctl of
            'True':
                Reads += YN(Host.EdTrue.Quantity.Editable()) + YN(Host.EdTrue.Free.Editable());
            'False':
                Reads += YN(Host.EdFalse.Quantity.Editable()) + YN(Host.EdFalse.Free.Editable());
            'RowTrue':
                Reads += YN(Host.EdRowTrue.Quantity.Editable()) + YN(Host.EdRowTrue.Free.Editable());
            'RowFalse':
                Reads += YN(Host.EdRowFalse.Quantity.Editable()) + YN(Host.EdRowFalse.Free.Editable());
        end;
    end;

    local procedure UseCP(var Host: TestPage "LT PFO CardPart Host")
    begin
        Reads += 'row=' + Host.No.Value() + ' first=';
        PartCP(Host);
        Reads += ' next=' + YN(Host.Next()) + ':';
        PartCP(Host);
        Host.Reopen.Invoke();
        Reads += ' reopen=';
        PartCP(Host);
        Reads += ' host=' + YN(Host.No.Editable()) + YN(Host.Editable());
    end;

    [ModalPageHandler]
    procedure ModalCP(var Host: TestPage "LT PFO CardPart Host")
    begin
        UseCP(Host);
    end;

    [PageHandler]
    procedure HandleCP(var Host: TestPage "LT PFO CardPart Host")
    begin
        UseCP(Host);
    end;

    local procedure PartLM(var Host: TestPage "LT PFO CodeLookup Card")
    begin
        case Ctl of
            'True':
                Reads += YN(Host.EdTrue.Quantity.Editable()) + YN(Host.EdTrue.Free.Editable());
            'False':
                Reads += YN(Host.EdFalse.Quantity.Editable()) + YN(Host.EdFalse.Free.Editable());
            'RowTrue':
                Reads += YN(Host.EdRowTrue.Quantity.Editable()) + YN(Host.EdRowTrue.Free.Editable());
            'RowFalse':
                Reads += YN(Host.EdRowFalse.Quantity.Editable()) + YN(Host.EdRowFalse.Free.Editable());
        end;
    end;

    local procedure UseLM(var Host: TestPage "LT PFO CodeLookup Card")
    begin
        Reads += 'row=' + Host.No.Value() + ' first=';
        PartLM(Host);
        Reads += ' next=' + YN(Host.Next()) + ':';
        PartLM(Host);
        Host.Reopen.Invoke();
        Reads += ' reopen=';
        PartLM(Host);
        Reads += ' host=' + YN(Host.No.Editable()) + YN(Host.Editable());
    end;

    [ModalPageHandler]
    procedure ModalLM(var Host: TestPage "LT PFO CodeLookup Card")
    begin
        UseLM(Host);
    end;

    [PageHandler]
    procedure HandleLM(var Host: TestPage "LT PFO CodeLookup Card")
    begin
        UseLM(Host);
    end;

    local procedure PartMV(var Host: TestPage "LT PFO Moved Card")
    begin
        case Ctl of
            'True':
                Reads += YN(Host.EdTrue.Quantity.Editable()) + YN(Host.EdTrue.Free.Editable());
            'False':
                Reads += YN(Host.EdFalse.Quantity.Editable()) + YN(Host.EdFalse.Free.Editable());
            'RowTrue':
                Reads += YN(Host.EdRowTrue.Quantity.Editable()) + YN(Host.EdRowTrue.Free.Editable());
            'RowFalse':
                Reads += YN(Host.EdRowFalse.Quantity.Editable()) + YN(Host.EdRowFalse.Free.Editable());
        end;
    end;

    local procedure UseMV(var Host: TestPage "LT PFO Moved Card")
    begin
        Reads += 'row=' + Host.No.Value() + ' first=';
        PartMV(Host);
        Reads += ' next=' + YN(Host.Next()) + ':';
        PartMV(Host);
        Host.Reopen.Invoke();
        Reads += ' reopen=';
        PartMV(Host);
        Reads += ' host=' + YN(Host.No.Editable()) + YN(Host.Editable());
    end;

    [ModalPageHandler]
    procedure ModalMV(var Host: TestPage "LT PFO Moved Card")
    begin
        UseMV(Host);
    end;

    [PageHandler]
    procedure HandleMV(var Host: TestPage "LT PFO Moved Card")
    begin
        UseMV(Host);
    end;

    [Test]
    [HandlerFunctions('Modal')]
    procedure PartOpens_RunModal_True()
    begin
        Initialize(3, true, 'True');
        Page.RunModal(Page::"LT PFO Card");
        Observer.Observe('reads', Reads);
        Observer.Expect('reads', 'row=H1 first=NN next=Y:NN reopen=NN host=YY');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('Modal')]
    procedure PartOpens_RunModal_False()
    begin
        Initialize(3, true, 'False');
        Page.RunModal(Page::"LT PFO Card");
        Observer.Observe('reads', Reads);
        Observer.Expect('reads', 'row=H1 first=NN next=Y:NN reopen=NN host=YY');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('Modal')]
    procedure PartOpens_RunModal_RowTrue()
    begin
        Initialize(3, true, 'RowTrue');
        Page.RunModal(Page::"LT PFO Card");
        Observer.Observe('reads', Reads);
        Observer.Expect('reads', 'row=H1 first=YY next=Y:YY reopen=YY host=YY');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('Modal')]
    procedure PartOpens_RunModal_RowFalse()
    begin
        Initialize(3, true, 'RowFalse');
        Page.RunModal(Page::"LT PFO Card");
        Observer.Observe('reads', Reads);
        Observer.Expect('reads', 'row=H1 first=NN next=Y:NN reopen=YY host=YY');
        Observer.Verify();
    end;

    [Test]
    procedure PartOpens_OpenEdit_True()
    var
        Host: TestPage "LT PFO Card";
    begin
        Initialize(3, true, 'True');
        Host.OpenEdit();
        Use(Host);
        Host.Close();
        Observer.Observe('reads', Reads);
        Observer.Expect('reads', 'row=H1 first=NN next=Y:NN reopen=NN host=YY');
        Observer.Verify();
    end;

    [Test]
    procedure PartOpens_OpenEdit_False()
    var
        Host: TestPage "LT PFO Card";
    begin
        Initialize(3, true, 'False');
        Host.OpenEdit();
        Use(Host);
        Host.Close();
        Observer.Observe('reads', Reads);
        Observer.Expect('reads', 'row=H1 first=NN next=Y:NN reopen=NN host=YY');
        Observer.Verify();
    end;

    [Test]
    procedure PartOpens_OpenEdit_RowTrue()
    var
        Host: TestPage "LT PFO Card";
    begin
        Initialize(3, true, 'RowTrue');
        Host.OpenEdit();
        Use(Host);
        Host.Close();
        Observer.Observe('reads', Reads);
        Observer.Expect('reads', 'row=H1 first=YY next=Y:YY reopen=YY host=YY');
        Observer.Verify();
    end;

    [Test]
    procedure PartOpens_OpenEdit_RowFalse()
    var
        Host: TestPage "LT PFO Card";
    begin
        Initialize(3, true, 'RowFalse');
        Host.OpenEdit();
        Use(Host);
        Host.Close();
        Observer.Observe('reads', Reads);
        Observer.Expect('reads', 'row=H1 first=NN next=Y:NN reopen=YY host=YY');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalCP')]
    procedure PartOpens_CardPartRunModal_True()
    begin
        Initialize(3, true, 'True');
        Page.RunModal(Page::"LT PFO CardPart Host");
        Observer.Observe('reads', Reads);
        Observer.Expect('reads', 'row=H1 first=NN next=Y:NN reopen=NN host=YY');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalCP')]
    procedure PartOpens_CardPartRunModal_False()
    begin
        Initialize(3, true, 'False');
        Page.RunModal(Page::"LT PFO CardPart Host");
        Observer.Observe('reads', Reads);
        Observer.Expect('reads', 'row=H1 first=NN next=Y:NN reopen=NN host=YY');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalCP')]
    procedure PartOpens_CardPartRunModal_RowTrue()
    begin
        Initialize(3, true, 'RowTrue');
        Page.RunModal(Page::"LT PFO CardPart Host");
        Observer.Observe('reads', Reads);
        Observer.Expect('reads', 'row=H1 first=YY next=Y:YY reopen=YY host=YY');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalCP')]
    procedure PartOpens_CardPartRunModal_RowFalse()
    begin
        Initialize(3, true, 'RowFalse');
        Page.RunModal(Page::"LT PFO CardPart Host");
        Observer.Observe('reads', Reads);
        Observer.Expect('reads', 'row=H1 first=NN next=Y:NN reopen=YY host=YY');
        Observer.Verify();
    end;

    [Test]
    procedure PartOpens_CardPartOpenEdit_True()
    var
        Host: TestPage "LT PFO CardPart Host";
    begin
        Initialize(3, true, 'True');
        Host.OpenEdit();
        UseCP(Host);
        Host.Close();
        Observer.Observe('reads', Reads);
        Observer.Expect('reads', 'row=H1 first=NN next=Y:NN reopen=NN host=YY');
        Observer.Verify();
    end;

    [Test]
    procedure PartOpens_CardPartOpenEdit_False()
    var
        Host: TestPage "LT PFO CardPart Host";
    begin
        Initialize(3, true, 'False');
        Host.OpenEdit();
        UseCP(Host);
        Host.Close();
        Observer.Observe('reads', Reads);
        Observer.Expect('reads', 'row=H1 first=NN next=Y:NN reopen=NN host=YY');
        Observer.Verify();
    end;

    [Test]
    procedure PartOpens_CardPartOpenEdit_RowTrue()
    var
        Host: TestPage "LT PFO CardPart Host";
    begin
        Initialize(3, true, 'RowTrue');
        Host.OpenEdit();
        UseCP(Host);
        Host.Close();
        Observer.Observe('reads', Reads);
        Observer.Expect('reads', 'row=H1 first=YY next=Y:YY reopen=YY host=YY');
        Observer.Verify();
    end;

    [Test]
    procedure PartOpens_CardPartOpenEdit_RowFalse()
    var
        Host: TestPage "LT PFO CardPart Host";
    begin
        Initialize(3, true, 'RowFalse');
        Host.OpenEdit();
        UseCP(Host);
        Host.Close();
        Observer.Observe('reads', Reads);
        Observer.Expect('reads', 'row=H1 first=NN next=Y:NN reopen=YY host=YY');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('Modal')]
    procedure PartOpens_NoPartRowRunModal_True()
    begin
        Initialize(3, false, 'True');
        Page.RunModal(Page::"LT PFO Card");
        Observer.Observe('reads', Reads);
        Observer.Expect('reads', 'row=H1 first=NN next=Y:NN reopen=NN host=YY');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('Modal')]
    procedure PartOpens_NoPartRowRunModal_False()
    begin
        Initialize(3, false, 'False');
        Page.RunModal(Page::"LT PFO Card");
        Observer.Observe('reads', Reads);
        Observer.Expect('reads', 'row=H1 first=NN next=Y:NN reopen=NN host=YY');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('Modal')]
    procedure PartOpens_NoPartRowRunModal_RowTrue()
    begin
        Initialize(3, false, 'RowTrue');
        Page.RunModal(Page::"LT PFO Card");
        Observer.Observe('reads', Reads);
        Observer.Expect('reads', 'row=H1 first=YY next=Y:YY reopen=YY host=YY');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('Modal')]
    procedure PartOpens_NoPartRowRunModal_RowFalse()
    begin
        Initialize(3, false, 'RowFalse');
        Page.RunModal(Page::"LT PFO Card");
        Observer.Observe('reads', Reads);
        Observer.Expect('reads', 'row=H1 first=NN next=Y:NN reopen=YY host=YY');
        Observer.Verify();
    end;

    [Test]
    procedure PartOpens_NoPartRowOpenEdit_True()
    var
        Host: TestPage "LT PFO Card";
    begin
        Initialize(3, false, 'True');
        Host.OpenEdit();
        Use(Host);
        Host.Close();
        Observer.Observe('reads', Reads);
        Observer.Expect('reads', 'row=H1 first=NN next=Y:NN reopen=NN host=YY');
        Observer.Verify();
    end;

    [Test]
    procedure PartOpens_NoPartRowOpenEdit_False()
    var
        Host: TestPage "LT PFO Card";
    begin
        Initialize(3, false, 'False');
        Host.OpenEdit();
        Use(Host);
        Host.Close();
        Observer.Observe('reads', Reads);
        Observer.Expect('reads', 'row=H1 first=NN next=Y:NN reopen=NN host=YY');
        Observer.Verify();
    end;

    [Test]
    procedure PartOpens_NoPartRowOpenEdit_RowTrue()
    var
        Host: TestPage "LT PFO Card";
    begin
        Initialize(3, false, 'RowTrue');
        Host.OpenEdit();
        Use(Host);
        Host.Close();
        Observer.Observe('reads', Reads);
        Observer.Expect('reads', 'row=H1 first=YY next=Y:YY reopen=YY host=YY');
        Observer.Verify();
    end;

    [Test]
    procedure PartOpens_NoPartRowOpenEdit_RowFalse()
    var
        Host: TestPage "LT PFO Card";
    begin
        Initialize(3, false, 'RowFalse');
        Host.OpenEdit();
        Use(Host);
        Host.Close();
        Observer.Observe('reads', Reads);
        Observer.Expect('reads', 'row=H1 first=NN next=Y:NN reopen=YY host=YY');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('Modal')]
    procedure PartOpens_NoHostRowRunModal_True()
    begin
        Initialize(0, true, 'True');
        Page.RunModal(Page::"LT PFO Card");
        Observer.Observe('reads', Reads);
        Observer.Expect('reads', 'row= first=NN next=N:NN reopen=NN host=NY');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('Modal')]
    procedure PartOpens_NoHostRowRunModal_False()
    begin
        Initialize(0, true, 'False');
        Page.RunModal(Page::"LT PFO Card");
        Observer.Observe('reads', Reads);
        Observer.Expect('reads', 'row= first=NN next=N:NN reopen=NN host=NY');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('Modal')]
    procedure PartOpens_NoHostRowRunModal_RowTrue()
    begin
        Initialize(0, true, 'RowTrue');
        Page.RunModal(Page::"LT PFO Card");
        Observer.Observe('reads', Reads);
        Observer.Expect('reads', 'row= first=NN next=N:NN reopen=NN host=NY');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('Modal')]
    procedure PartOpens_NoHostRowRunModal_RowFalse()
    begin
        Initialize(0, true, 'RowFalse');
        Page.RunModal(Page::"LT PFO Card");
        Observer.Observe('reads', Reads);
        Observer.Expect('reads', 'row= first=NN next=N:NN reopen=NN host=NY');
        Observer.Verify();
    end;

    [Test]
    procedure PartOpens_NoHostRowOpenEdit_True()
    var
        Host: TestPage "LT PFO Card";
    begin
        Initialize(0, true, 'True');
        Host.OpenEdit();
        Use(Host);
        Host.Close();
        Observer.Observe('reads', Reads);
        Observer.Expect('reads', 'row= first=NN next=N:NN reopen=NN host=NY');
        Observer.Verify();
    end;

    [Test]
    procedure PartOpens_NoHostRowOpenEdit_False()
    var
        Host: TestPage "LT PFO Card";
    begin
        Initialize(0, true, 'False');
        Host.OpenEdit();
        Use(Host);
        Host.Close();
        Observer.Observe('reads', Reads);
        Observer.Expect('reads', 'row= first=NN next=N:NN reopen=NN host=NY');
        Observer.Verify();
    end;

    [Test]
    procedure PartOpens_NoHostRowOpenEdit_RowTrue()
    var
        Host: TestPage "LT PFO Card";
    begin
        Initialize(0, true, 'RowTrue');
        Host.OpenEdit();
        Use(Host);
        Host.Close();
        Observer.Observe('reads', Reads);
        Observer.Expect('reads', 'row= first=NN next=N:NN reopen=NN host=NY');
        Observer.Verify();
    end;

    [Test]
    procedure PartOpens_NoHostRowOpenEdit_RowFalse()
    var
        Host: TestPage "LT PFO Card";
    begin
        Initialize(0, true, 'RowFalse');
        Host.OpenEdit();
        Use(Host);
        Host.Close();
        Observer.Observe('reads', Reads);
        Observer.Expect('reads', 'row= first=NN next=N:NN reopen=NN host=NY');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('Modal')]
    procedure PartOpens_SetTableViewModal_True()
    var
        Head: Record "LT PFO Head";
        HostPage: Page "LT PFO Card";
    begin
        Initialize(3, true, 'True');
        Head.SetRange("No.", 'H2', 'H3');
        HostPage.SetTableView(Head);
        HostPage.RunModal();
        Observer.Observe('reads', Reads);
        Observer.Expect('reads', 'row=H2 first=NN next=Y:NN reopen=NN host=YY');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('Modal')]
    procedure PartOpens_SetTableViewModal_False()
    var
        Head: Record "LT PFO Head";
        HostPage: Page "LT PFO Card";
    begin
        Initialize(3, true, 'False');
        Head.SetRange("No.", 'H2', 'H3');
        HostPage.SetTableView(Head);
        HostPage.RunModal();
        Observer.Observe('reads', Reads);
        Observer.Expect('reads', 'row=H2 first=NN next=Y:NN reopen=NN host=YY');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('Modal')]
    procedure PartOpens_SetTableViewModal_RowTrue()
    var
        Head: Record "LT PFO Head";
        HostPage: Page "LT PFO Card";
    begin
        Initialize(3, true, 'RowTrue');
        Head.SetRange("No.", 'H2', 'H3');
        HostPage.SetTableView(Head);
        HostPage.RunModal();
        Observer.Observe('reads', Reads);
        Observer.Expect('reads', 'row=H2 first=YY next=Y:YY reopen=YY host=YY');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('Modal')]
    procedure PartOpens_SetTableViewModal_RowFalse()
    var
        Head: Record "LT PFO Head";
        HostPage: Page "LT PFO Card";
    begin
        Initialize(3, true, 'RowFalse');
        Head.SetRange("No.", 'H2', 'H3');
        HostPage.SetTableView(Head);
        HostPage.RunModal();
        Observer.Observe('reads', Reads);
        Observer.Expect('reads', 'row=H2 first=NN next=Y:NN reopen=YY host=YY');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure PartOpens_SetTableViewRun_True()
    var
        Head: Record "LT PFO Head";
        HostPage: Page "LT PFO Card";
    begin
        Initialize(3, true, 'True');
        Head.SetRange("No.", 'H2', 'H3');
        HostPage.SetTableView(Head);
        HostPage.Run();
        Observer.Observe('reads', Reads);
        Observer.Expect('reads', 'row=H2 first=NN next=Y:NN reopen=NN host=YY');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure PartOpens_SetTableViewRun_False()
    var
        Head: Record "LT PFO Head";
        HostPage: Page "LT PFO Card";
    begin
        Initialize(3, true, 'False');
        Head.SetRange("No.", 'H2', 'H3');
        HostPage.SetTableView(Head);
        HostPage.Run();
        Observer.Observe('reads', Reads);
        Observer.Expect('reads', 'row=H2 first=NN next=Y:NN reopen=NN host=YY');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure PartOpens_SetTableViewRun_RowTrue()
    var
        Head: Record "LT PFO Head";
        HostPage: Page "LT PFO Card";
    begin
        Initialize(3, true, 'RowTrue');
        Head.SetRange("No.", 'H2', 'H3');
        HostPage.SetTableView(Head);
        HostPage.Run();
        Observer.Observe('reads', Reads);
        Observer.Expect('reads', 'row=H2 first=YY next=Y:YY reopen=YY host=YY');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure PartOpens_SetTableViewRun_RowFalse()
    var
        Head: Record "LT PFO Head";
        HostPage: Page "LT PFO Card";
    begin
        Initialize(3, true, 'RowFalse');
        Head.SetRange("No.", 'H2', 'H3');
        HostPage.SetTableView(Head);
        HostPage.Run();
        Observer.Observe('reads', Reads);
        Observer.Expect('reads', 'row=H2 first=NN next=Y:NN reopen=YY host=YY');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('Modal')]
    procedure PartOpens_LookupStatic_True()
    begin
        Initialize(3, true, 'True');
        if Page.RunModal(Page::"LT PFO Card") = Action::LookupOK then;
        Observer.Observe('reads', Reads);
        Observer.Expect('reads', 'row=H1 first=YY next=Y:YY reopen=YY host=YY');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('Modal')]
    procedure PartOpens_LookupStatic_False()
    begin
        Initialize(3, true, 'False');
        if Page.RunModal(Page::"LT PFO Card") = Action::LookupOK then;
        Observer.Observe('reads', Reads);
        Observer.Expect('reads', 'row=H1 first=NN next=Y:NN reopen=NN host=YY');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('Modal')]
    procedure PartOpens_LookupStatic_RowTrue()
    begin
        Initialize(3, true, 'RowTrue');
        if Page.RunModal(Page::"LT PFO Card") = Action::LookupOK then;
        Observer.Observe('reads', Reads);
        Observer.Expect('reads', 'row=H1 first=YY next=Y:YY reopen=YY host=YY');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('Modal')]
    procedure PartOpens_LookupStatic_RowFalse()
    begin
        Initialize(3, true, 'RowFalse');
        if Page.RunModal(Page::"LT PFO Card") = Action::LookupOK then;
        Observer.Observe('reads', Reads);
        Observer.Expect('reads', 'row=H1 first=NN next=Y:NN reopen=YY host=YY');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('Modal')]
    procedure PartOpens_LookupStaticRec_True()
    var
        Head: Record "LT PFO Head";
    begin
        Initialize(3, true, 'True');
        Head.Get('H1');
        if Page.RunModal(Page::"LT PFO Card", Head) = Action::LookupOK then;
        Observer.Observe('reads', Reads);
        Observer.Expect('reads', 'row=H1 first=YY next=Y:YY reopen=YY host=YY');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('Modal')]
    procedure PartOpens_LookupStaticRec_False()
    var
        Head: Record "LT PFO Head";
    begin
        Initialize(3, true, 'False');
        Head.Get('H1');
        if Page.RunModal(Page::"LT PFO Card", Head) = Action::LookupOK then;
        Observer.Observe('reads', Reads);
        Observer.Expect('reads', 'row=H1 first=NN next=Y:NN reopen=NN host=YY');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('Modal')]
    procedure PartOpens_LookupStaticRec_RowTrue()
    var
        Head: Record "LT PFO Head";
    begin
        Initialize(3, true, 'RowTrue');
        Head.Get('H1');
        if Page.RunModal(Page::"LT PFO Card", Head) = Action::LookupOK then;
        Observer.Observe('reads', Reads);
        Observer.Expect('reads', 'row=H1 first=YY next=Y:YY reopen=YY host=YY');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('Modal')]
    procedure PartOpens_LookupStaticRec_RowFalse()
    var
        Head: Record "LT PFO Head";
    begin
        Initialize(3, true, 'RowFalse');
        Head.Get('H1');
        if Page.RunModal(Page::"LT PFO Card", Head) = Action::LookupOK then;
        Observer.Observe('reads', Reads);
        Observer.Expect('reads', 'row=H1 first=NN next=Y:NN reopen=YY host=YY');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('Modal')]
    procedure PartOpens_LookupRelation_True()
    var
        Caller: TestPage "LT PFO Caller";
    begin
        Initialize(3, true, 'True');
        Caller.OpenEdit();
        Caller.Ref.Lookup();
        Caller.Close();
        Observer.Observe('reads', Reads);
        Observer.Expect('reads', 'row=H1 first=NY next=Y:NY reopen=NY host=NN');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('Modal')]
    procedure PartOpens_LookupRelation_False()
    var
        Caller: TestPage "LT PFO Caller";
    begin
        Initialize(3, true, 'False');
        Caller.OpenEdit();
        Caller.Ref.Lookup();
        Caller.Close();
        Observer.Observe('reads', Reads);
        Observer.Expect('reads', 'row=H1 first=NN next=Y:NN reopen=NN host=NN');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('Modal')]
    procedure PartOpens_LookupRelation_RowTrue()
    var
        Caller: TestPage "LT PFO Caller";
    begin
        Initialize(3, true, 'RowTrue');
        Caller.OpenEdit();
        Caller.Ref.Lookup();
        Caller.Close();
        Observer.Observe('reads', Reads);
        Observer.Expect('reads', 'row=H1 first=NY next=Y:NY reopen=NY host=NN');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('Modal')]
    procedure PartOpens_LookupRelation_RowFalse()
    var
        Caller: TestPage "LT PFO Caller";
    begin
        Initialize(3, true, 'RowFalse');
        Caller.OpenEdit();
        Caller.Ref.Lookup();
        Caller.Close();
        Observer.Observe('reads', Reads);
        Observer.Expect('reads', 'row=H1 first=NN next=Y:NN reopen=NY host=NN');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalLM')]
    procedure PartOpens_CodeLookupRunModal_True()
    begin
        Initialize(3, true, 'True');
        Page.RunModal(Page::"LT PFO CodeLookup Card");
        Observer.Observe('reads', Reads);
        Observer.Expect('reads', 'row=H1 first=NN next=Y:NN reopen=NN host=YY');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalLM')]
    procedure PartOpens_CodeLookupRunModal_False()
    begin
        Initialize(3, true, 'False');
        Page.RunModal(Page::"LT PFO CodeLookup Card");
        Observer.Observe('reads', Reads);
        Observer.Expect('reads', 'row=H1 first=NN next=Y:NN reopen=NN host=YY');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalLM')]
    procedure PartOpens_CodeLookupRunModal_RowTrue()
    begin
        Initialize(3, true, 'RowTrue');
        Page.RunModal(Page::"LT PFO CodeLookup Card");
        Observer.Observe('reads', Reads);
        Observer.Expect('reads', 'row=H1 first=YY next=Y:YY reopen=YY host=YY');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalLM')]
    procedure PartOpens_CodeLookupRunModal_RowFalse()
    begin
        Initialize(3, true, 'RowFalse');
        Page.RunModal(Page::"LT PFO CodeLookup Card");
        Observer.Observe('reads', Reads);
        Observer.Expect('reads', 'row=H1 first=NN next=Y:NN reopen=YY host=YY');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalLM')]
    procedure PartOpens_CodeLookupVariable_True()
    var
        HostPage: Page "LT PFO CodeLookup Card";
    begin
        Initialize(3, true, 'True');
        HostPage.RunModal();
        Observer.Observe('reads', Reads);
        Observer.Expect('reads', 'row=H1 first=NN next=Y:NN reopen=NN host=YY');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalLM')]
    procedure PartOpens_CodeLookupVariable_False()
    var
        HostPage: Page "LT PFO CodeLookup Card";
    begin
        Initialize(3, true, 'False');
        HostPage.RunModal();
        Observer.Observe('reads', Reads);
        Observer.Expect('reads', 'row=H1 first=NN next=Y:NN reopen=NN host=YY');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalLM')]
    procedure PartOpens_CodeLookupVariable_RowTrue()
    var
        HostPage: Page "LT PFO CodeLookup Card";
    begin
        Initialize(3, true, 'RowTrue');
        HostPage.RunModal();
        Observer.Observe('reads', Reads);
        Observer.Expect('reads', 'row=H1 first=YY next=Y:YY reopen=YY host=YY');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalLM')]
    procedure PartOpens_CodeLookupVariable_RowFalse()
    var
        HostPage: Page "LT PFO CodeLookup Card";
    begin
        Initialize(3, true, 'RowFalse');
        HostPage.RunModal();
        Observer.Observe('reads', Reads);
        Observer.Expect('reads', 'row=H1 first=NN next=Y:NN reopen=YY host=YY');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalMV')]
    procedure PartOpens_MovedRunModal_True()
    var
        Head: Record "LT PFO Head";
    begin
        Initialize(3, true, 'True');
        Head.Get('H1');
        Page.RunModal(Page::"LT PFO Moved Card", Head);
        Observer.Observe('reads', Reads);
        Observer.Expect('reads', 'row=H1 first=NN next=Y:NN reopen=NN host=YY');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalMV')]
    procedure PartOpens_MovedRunModal_False()
    var
        Head: Record "LT PFO Head";
    begin
        Initialize(3, true, 'False');
        Head.Get('H1');
        Page.RunModal(Page::"LT PFO Moved Card", Head);
        Observer.Observe('reads', Reads);
        Observer.Expect('reads', 'row=H1 first=NN next=Y:NN reopen=NN host=YY');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalMV')]
    procedure PartOpens_MovedRunModal_RowTrue()
    var
        Head: Record "LT PFO Head";
    begin
        Initialize(3, true, 'RowTrue');
        Head.Get('H1');
        Page.RunModal(Page::"LT PFO Moved Card", Head);
        Observer.Observe('reads', Reads);
        Observer.Expect('reads', 'row=H1 first=YY next=Y:YY reopen=YY host=YY');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalMV')]
    procedure PartOpens_MovedRunModal_RowFalse()
    var
        Head: Record "LT PFO Head";
    begin
        Initialize(3, true, 'RowFalse');
        Head.Get('H1');
        Page.RunModal(Page::"LT PFO Moved Card", Head);
        Observer.Observe('reads', Reads);
        Observer.Expect('reads', 'row=H1 first=NN next=Y:NN reopen=YY host=YY');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalMV')]
    procedure PartOpens_MovedVariable_True()
    var
        Head: Record "LT PFO Head";
        HostPage: Page "LT PFO Moved Card";
    begin
        Initialize(3, true, 'True');
        Head.Get('H1');
        HostPage.SetRecord(Head);
        HostPage.RunModal();
        Observer.Observe('reads', Reads);
        Observer.Expect('reads', 'row=H1 first=NN next=Y:NN reopen=NN host=YY');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalMV')]
    procedure PartOpens_MovedVariable_False()
    var
        Head: Record "LT PFO Head";
        HostPage: Page "LT PFO Moved Card";
    begin
        Initialize(3, true, 'False');
        Head.Get('H1');
        HostPage.SetRecord(Head);
        HostPage.RunModal();
        Observer.Observe('reads', Reads);
        Observer.Expect('reads', 'row=H1 first=NN next=Y:NN reopen=NN host=YY');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalMV')]
    procedure PartOpens_MovedVariable_RowTrue()
    var
        Head: Record "LT PFO Head";
        HostPage: Page "LT PFO Moved Card";
    begin
        Initialize(3, true, 'RowTrue');
        Head.Get('H1');
        HostPage.SetRecord(Head);
        HostPage.RunModal();
        Observer.Observe('reads', Reads);
        Observer.Expect('reads', 'row=H1 first=YY next=Y:YY reopen=YY host=YY');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalMV')]
    procedure PartOpens_MovedVariable_RowFalse()
    var
        Head: Record "LT PFO Head";
        HostPage: Page "LT PFO Moved Card";
    begin
        Initialize(3, true, 'RowFalse');
        Head.Get('H1');
        HostPage.SetRecord(Head);
        HostPage.RunModal();
        Observer.Observe('reads', Reads);
        Observer.Expect('reads', 'row=H1 first=NN next=Y:NN reopen=YY host=YY');
        Observer.Verify();
    end;

    [Test]
    procedure PartOpens_ViewOpenView_True()
    var
        Host: TestPage "LT PFO Card";
    begin
        Initialize(3, true, 'True');
        Host.OpenView();
        Use(Host);
        Host.Close();
        Observer.Observe('reads', Reads);
        Observer.Expect('reads', 'row=H1 first=NY next=Y:NY reopen=NY host=NN');
        Observer.Verify();
    end;

    [Test]
    procedure PartOpens_ViewOpenView_False()
    var
        Host: TestPage "LT PFO Card";
    begin
        Initialize(3, true, 'False');
        Host.OpenView();
        Use(Host);
        Host.Close();
        Observer.Observe('reads', Reads);
        Observer.Expect('reads', 'row=H1 first=NN next=Y:NN reopen=NN host=NN');
        Observer.Verify();
    end;

    [Test]
    procedure PartOpens_ViewOpenView_RowTrue()
    var
        Host: TestPage "LT PFO Card";
    begin
        Initialize(3, true, 'RowTrue');
        Host.OpenView();
        Use(Host);
        Host.Close();
        Observer.Observe('reads', Reads);
        Observer.Expect('reads', 'row=H1 first=NY next=Y:NY reopen=NY host=NN');
        Observer.Verify();
    end;

    [Test]
    procedure PartOpens_ViewOpenView_RowFalse()
    var
        Host: TestPage "LT PFO Card";
    begin
        Initialize(3, true, 'RowFalse');
        Host.OpenView();
        Use(Host);
        Host.Close();
        Observer.Observe('reads', Reads);
        Observer.Expect('reads', 'row=H1 first=NN next=Y:NN reopen=NY host=NN');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure PartOpens_ViewAction_True()
    var
        Caller: TestPage "LT PFO Caller";
    begin
        Initialize(3, true, 'True');
        Caller.OpenEdit();
        Caller.ViewIt.Invoke();
        Caller.Close();
        Observer.Observe('reads', Reads);
        Observer.Expect('reads', 'row=H1 first=NY next=Y:NY reopen=NY host=NN');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure PartOpens_ViewAction_False()
    var
        Caller: TestPage "LT PFO Caller";
    begin
        Initialize(3, true, 'False');
        Caller.OpenEdit();
        Caller.ViewIt.Invoke();
        Caller.Close();
        Observer.Observe('reads', Reads);
        Observer.Expect('reads', 'row=H1 first=NN next=Y:NN reopen=NN host=NN');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure PartOpens_ViewAction_RowTrue()
    var
        Caller: TestPage "LT PFO Caller";
    begin
        Initialize(3, true, 'RowTrue');
        Caller.OpenEdit();
        Caller.ViewIt.Invoke();
        Caller.Close();
        Observer.Observe('reads', Reads);
        Observer.Expect('reads', 'row=H1 first=NY next=Y:NY reopen=NY host=NN');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure PartOpens_ViewAction_RowFalse()
    var
        Caller: TestPage "LT PFO Caller";
    begin
        Initialize(3, true, 'RowFalse');
        Caller.OpenEdit();
        Caller.ViewIt.Invoke();
        Caller.Close();
        Observer.Observe('reads', Reads);
        Observer.Expect('reads', 'row=H1 first=NN next=Y:NN reopen=NY host=NN');
        Observer.Verify();
    end;

    [Test]
    procedure PartOpens_NewOpenNew_True()
    var
        Host: TestPage "LT PFO Card";
    begin
        Initialize(3, true, 'True');
        Host.OpenNew();
        Use(Host);
        Host.Close();
        Observer.Observe('reads', Reads);
        Observer.Expect('reads', 'row= first=YY next=Y:YY reopen=YY host=YY');
        Observer.Verify();
    end;

    [Test]
    procedure PartOpens_NewOpenNew_False()
    var
        Host: TestPage "LT PFO Card";
    begin
        Initialize(3, true, 'False');
        Host.OpenNew();
        Use(Host);
        Host.Close();
        Observer.Observe('reads', Reads);
        Observer.Expect('reads', 'row= first=NN next=Y:NN reopen=NN host=YY');
        Observer.Verify();
    end;

    [Test]
    procedure PartOpens_NewOpenNew_RowTrue()
    var
        Host: TestPage "LT PFO Card";
    begin
        Initialize(3, true, 'RowTrue');
        Host.OpenNew();
        Use(Host);
        Host.Close();
        Observer.Observe('reads', Reads);
        Observer.Expect('reads', 'row= first=NN next=Y:YY reopen=YY host=YY');
        Observer.Verify();
    end;

    [Test]
    procedure PartOpens_NewOpenNew_RowFalse()
    var
        Host: TestPage "LT PFO Card";
    begin
        Initialize(3, true, 'RowFalse');
        Host.OpenNew();
        Use(Host);
        Host.Close();
        Observer.Observe('reads', Reads);
        Observer.Expect('reads', 'row= first=YY next=Y:NN reopen=YY host=YY');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure PartOpens_NewAction_True()
    var
        Caller: TestPage "LT PFO Caller";
    begin
        Initialize(3, true, 'True');
        Caller.OpenEdit();
        Caller.NewIt.Invoke();
        Caller.Close();
        Observer.Observe('reads', Reads);
        Observer.Expect('reads', 'row= first=YY next=Y:YY reopen=YY host=YY');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure PartOpens_NewAction_False()
    var
        Caller: TestPage "LT PFO Caller";
    begin
        Initialize(3, true, 'False');
        Caller.OpenEdit();
        Caller.NewIt.Invoke();
        Caller.Close();
        Observer.Observe('reads', Reads);
        Observer.Expect('reads', 'row= first=NN next=Y:NN reopen=NN host=YY');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure PartOpens_NewAction_RowTrue()
    var
        Caller: TestPage "LT PFO Caller";
    begin
        Initialize(3, true, 'RowTrue');
        Caller.OpenEdit();
        Caller.NewIt.Invoke();
        Caller.Close();
        Observer.Observe('reads', Reads);
        Observer.Expect('reads', 'row= first=NN next=Y:YY reopen=YY host=YY');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure PartOpens_NewAction_RowFalse()
    var
        Caller: TestPage "LT PFO Caller";
    begin
        Initialize(3, true, 'RowFalse');
        Caller.OpenEdit();
        Caller.NewIt.Invoke();
        Caller.Close();
        Observer.Observe('reads', Reads);
        Observer.Expect('reads', 'row= first=YY next=Y:NN reopen=YY host=YY');
        Observer.Verify();
    end;
}
