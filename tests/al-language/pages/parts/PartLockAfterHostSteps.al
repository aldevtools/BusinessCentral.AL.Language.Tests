// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-editable-property
// Scope: in-scope
// Fixtures used: Probe Observer (69160); tables 79804 and 79805 (PartEditableMatrix.al); own table 68007, pages 68068 to
//   68071, codeunits 68036 (a SingleInstance switch) and 68040 (the tests)
// local object: the triggers of the host's fields and actions, the part controls' Editable expressions and the lock in the
//   part's OnOpenPage are what the tests measure.
// Probe (al-runner pull request 11844): a part locks itself with CurrPage.Editable(false) in OnOpenPage. Three part controls
//   show it: no Editable, Editable = a page variable, Editable = Rec.Open. The tests turn the variable or Rec.Open with one
//   step of the host (a find, a move over a row, a drill-down, an assist edit, a lookup, a relation lookup, a filter, a new
//   row, an assignment to Value) and back with the next one, without a read between. The answer per part is Quantity.Editable(),
//   Quantity.Enabled() and Free.Editable() (Free is a page variable). The PartFirst tests turn an expression between the
//   open of the parts and the first row of the host: true at OnOpenPage, then taken from the row.
// BC versions: 27, 28, 29

table 68007 "LT PLS Head"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[10]) { Caption = 'No.'; }
        field(2; Open; Boolean) { Caption = 'Open'; }
        field(3; Turner; Code[10])
        {
            Caption = 'Turner';

            trigger OnLookup()
            begin
                Rec.Open := not Rec.Open;
            end;
        }
        field(4; Related; Code[10]) { Caption = 'Related'; }
        field(5; Status; Option) { Caption = 'Status'; OptionMembers = Open,Released; OptionCaption = 'Open,Released'; }
    }

    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

page 68068 "LT PLS Heads"
{
    PageType = List;
    SourceTable = "LT PEM Head";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
            }
        }
    }
}

page 68069 "LT PLS Lines"
{
    PageType = ListPart;
    SourceTable = "LT PEM Line";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(Quantity; Rec.Quantity) { ApplicationArea = All; }
                field(Free; FreeValue) { ApplicationArea = All; Caption = 'Free'; }
            }
        }
    }

    trigger OnOpenPage()
    begin
        CurrPage.Editable(false);
    end;

    trigger OnAfterGetRecord()
    begin
        FreeValue := Rec.Quantity;
    end;

    var
        FreeValue: Decimal;
}

page 68070 "LT PLS Card"
{
    PageType = Card;
    SourceTable = "LT PLS Head";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(No; Rec."No.")
                {
                    ApplicationArea = All;
                }
                field(DrillTurn; V1)
                {
                    ApplicationArea = All;

                    trigger OnDrillDown()
                    begin
                        Flag := not Flag;
                    end;
                }
                field(DrillBoth; V2)
                {
                    ApplicationArea = All;

                    trigger OnDrillDown()
                    begin
                        Flag := not Flag;
                        Flag := not Flag;
                    end;
                }
                field(DrillErr; V3)
                {
                    ApplicationArea = All;

                    trigger OnDrillDown()
                    begin
                        Flag := not Flag;
                        Error('Stop');
                    end;
                }
                field(AssistTurn; V4)
                {
                    ApplicationArea = All;

                    trigger OnAssistEdit()
                    begin
                        Flag := not Flag;
                    end;
                }
                field(AssistErr; V5)
                {
                    ApplicationArea = All;

                    trigger OnAssistEdit()
                    begin
                        Flag := not Flag;
                        Error('Stop');
                    end;
                }
                field(LookTurn; V6)
                {
                    ApplicationArea = All;

                    trigger OnLookup(var Text: Text): Boolean
                    begin
                        Flag := not Flag;
                        exit(false);
                    end;
                }
                field(LookErr; V7)
                {
                    ApplicationArea = All;

                    trigger OnLookup(var Text: Text): Boolean
                    begin
                        Flag := not Flag;
                        Error('Stop');
                    end;
                }
                field(LookPick; V8)
                {
                    ApplicationArea = All;

                    trigger OnLookup(var Text: Text): Boolean
                    begin
                        Flag := not Flag;
                        Text := Text + 'A';
                        exit(true);
                    end;
                }
                field(LookSet; V9)
                {
                    ApplicationArea = All;

                    trigger OnLookup(var Text: Text): Boolean
                    begin
                        Text := Text + 'A';
                        exit(true);
                    end;

                    trigger OnValidate()
                    begin
                        Flag := not Flag;
                    end;
                }
                field(RelSet; Rec.Related)
                {
                    ApplicationArea = All;
                    TableRelation = "LT PEM Head";
                    LookupPageId = "LT PLS Heads";

                    trigger OnValidate()
                    begin
                        Flag := not Flag;
                    end;
                }
                field(TabTurn; Rec.Turner)
                {
                    ApplicationArea = All;
                }
                field(ValErr; V10)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Flag := not Flag;
                        Error('Stop');
                    end;
                }
            }
            part(Plain; "LT PLS Lines")
            {
                ApplicationArea = All;
                SubPageLink = Head = field("No.");
            }
            part(EdFlag; "LT PLS Lines")
            {
                ApplicationArea = All;
                Editable = Flag;
                SubPageLink = Head = field("No.");
            }
            part(EdRec; "LT PLS Lines")
            {
                ApplicationArea = All;
                Editable = Rec.Open;
                SubPageLink = Head = field("No.");
            }
            part(EdStatus; "LT PLS Lines")
            {
                ApplicationArea = All;
                Editable = Rec.Status = Rec.Status::Open;
                SubPageLink = Head = field("No.");
            }
            part(EdShown; "LT PLS Lines")
            {
                ApplicationArea = All;
                Editable = Shown;
                SubPageLink = Head = field("No.");
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(TurnFlag)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Flag := not Flag;
                end;
            }
            action(TurnBoth)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Flag := not Flag;
                    Flag := not Flag;
                end;
            }
            action(TurnErr)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Flag := not Flag;
                    Error('Stop');
                end;
            }
            action(Reopen)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Status := Rec.Status::Open;
                    Rec.Modify(false);
                    Shown := true;
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        Flag := Mode.GetFlag();
        Shown := true;
    end;

    trigger OnAfterGetCurrRecord()
    begin
        if Mode.MoveTurns() then
            Flag := Mode.GetFlag() <> (Rec."No." in ['H2', '']);
        Shown := Rec.Status = Rec.Status::Open;
    end;

    var
        Mode: Codeunit "LT PLS Mode";
        Flag: Boolean;
        Shown: Boolean;
        V1, V2, V3, V4, V5, V6, V7, V8, V9, V10: Text[30];
}

page 68071 "LT PLS Document"
{
    PageType = Document;
    SourceTable = "LT PLS Head";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(No; Rec."No.")
                {
                    ApplicationArea = All;
                }
                field(DrillTurn; V1)
                {
                    ApplicationArea = All;

                    trigger OnDrillDown()
                    begin
                        Flag := not Flag;
                    end;
                }
                field(DrillBoth; V2)
                {
                    ApplicationArea = All;

                    trigger OnDrillDown()
                    begin
                        Flag := not Flag;
                        Flag := not Flag;
                    end;
                }
                field(DrillErr; V3)
                {
                    ApplicationArea = All;

                    trigger OnDrillDown()
                    begin
                        Flag := not Flag;
                        Error('Stop');
                    end;
                }
                field(AssistTurn; V4)
                {
                    ApplicationArea = All;

                    trigger OnAssistEdit()
                    begin
                        Flag := not Flag;
                    end;
                }
                field(AssistErr; V5)
                {
                    ApplicationArea = All;

                    trigger OnAssistEdit()
                    begin
                        Flag := not Flag;
                        Error('Stop');
                    end;
                }
                field(LookTurn; V6)
                {
                    ApplicationArea = All;

                    trigger OnLookup(var Text: Text): Boolean
                    begin
                        Flag := not Flag;
                        exit(false);
                    end;
                }
                field(LookErr; V7)
                {
                    ApplicationArea = All;

                    trigger OnLookup(var Text: Text): Boolean
                    begin
                        Flag := not Flag;
                        Error('Stop');
                    end;
                }
                field(LookPick; V8)
                {
                    ApplicationArea = All;

                    trigger OnLookup(var Text: Text): Boolean
                    begin
                        Flag := not Flag;
                        Text := Text + 'A';
                        exit(true);
                    end;
                }
                field(LookSet; V9)
                {
                    ApplicationArea = All;

                    trigger OnLookup(var Text: Text): Boolean
                    begin
                        Text := Text + 'A';
                        exit(true);
                    end;

                    trigger OnValidate()
                    begin
                        Flag := not Flag;
                    end;
                }
                field(RelSet; Rec.Related)
                {
                    ApplicationArea = All;
                    TableRelation = "LT PEM Head";
                    LookupPageId = "LT PLS Heads";

                    trigger OnValidate()
                    begin
                        Flag := not Flag;
                    end;
                }
                field(TabTurn; Rec.Turner)
                {
                    ApplicationArea = All;
                }
                field(ValErr; V10)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Flag := not Flag;
                        Error('Stop');
                    end;
                }
            }
            part(Plain; "LT PLS Lines")
            {
                ApplicationArea = All;
                SubPageLink = Head = field("No.");
            }
            part(EdFlag; "LT PLS Lines")
            {
                ApplicationArea = All;
                Editable = Flag;
                SubPageLink = Head = field("No.");
            }
            part(EdRec; "LT PLS Lines")
            {
                ApplicationArea = All;
                Editable = Rec.Open;
                SubPageLink = Head = field("No.");
            }
            part(EdStatus; "LT PLS Lines")
            {
                ApplicationArea = All;
                Editable = Rec.Status = Rec.Status::Open;
                SubPageLink = Head = field("No.");
            }
            part(EdShown; "LT PLS Lines")
            {
                ApplicationArea = All;
                Editable = Shown;
                SubPageLink = Head = field("No.");
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(TurnFlag)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Flag := not Flag;
                end;
            }
            action(TurnBoth)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Flag := not Flag;
                    Flag := not Flag;
                end;
            }
            action(TurnErr)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Flag := not Flag;
                    Error('Stop');
                end;
            }
            action(Reopen)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Status := Rec.Status::Open;
                    Rec.Modify(false);
                    Shown := true;
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        Flag := Mode.GetFlag();
        Shown := true;
    end;

    trigger OnAfterGetCurrRecord()
    begin
        if Mode.MoveTurns() then
            Flag := Mode.GetFlag() <> (Rec."No." in ['H2', '']);
        Shown := Rec.Status = Rec.Status::Open;
    end;

    var
        Mode: Codeunit "LT PLS Mode";
        Flag: Boolean;
        Shown: Boolean;
        V1, V2, V3, V4, V5, V6, V7, V8, V9, V10: Text[30];
}

codeunit 68036 "LT PLS Mode"
{
    SingleInstance = true;

    var
        FlagValue: Boolean;
        MoveValue: Boolean;
        Result: Text;

    procedure Start(NewFlag: Boolean; NewMove: Boolean)
    begin
        FlagValue := NewFlag;
        MoveValue := NewMove;
        Result := '';
    end;

    procedure GetFlag(): Boolean
    begin
        exit(FlagValue);
    end;

    procedure MoveTurns(): Boolean
    begin
        exit(MoveValue);
    end;

    procedure Put(Value: Text)
    begin
        Result += Value;
    end;

    procedure YN(Value: Boolean): Text
    begin
        if Value then
            exit('Y');
        exit('N');
    end;

    procedure Take(): Text
    begin
        exit(Result);
    end;
}

codeunit 68040 "LT PLS Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Mode: Codeunit "LT PLS Mode";
        Observer: Codeunit "Probe Observer";

    local procedure Initialize(Flag: Boolean; Move: Boolean; Rows: Integer)
    var
        Head: Record "LT PLS Head";
        Related: Record "LT PEM Head";
        Line: Record "LT PEM Line";
        I: Integer;
    begin
        Head.DeleteAll(false);
        Related.DeleteAll(false);
        Line.DeleteAll(false);
        for I := 1 to Rows do begin
            Head."No." := CopyStr(StrSubstNo('H%1', I), 1, 10);
            Head.Open := Flag <> (I = 2);
            Head.Status := Head.Status::Released;
            Head.Insert(false);
            Related."No." := Head."No.";
            Related.Insert(false);
            Line."No." := CopyStr(StrSubstNo('L%1', I), 1, 20);
            Line.Head := Head."No.";
            Line.Quantity := I;
            Line.Insert(false);
        end;
        Mode.Start(Flag, Move);
    end;

    local procedure SetStatusOpen()
    var
        Head: Record "LT PLS Head";
    begin
        Head.ModifyAll(Status, Head.Status::Open, false);
    end;

    local procedure ReadCard(var Host: TestPage "LT PLS Card")
    begin
        Mode.Put(' ' + Mode.YN(Host.Plain.Quantity.Editable()) + Mode.YN(Host.Plain.Quantity.Enabled()) + Mode.YN(Host.Plain.Free.Editable()));
        Mode.Put(' ' + Mode.YN(Host.EdFlag.Quantity.Editable()) + Mode.YN(Host.EdFlag.Quantity.Enabled()) + Mode.YN(Host.EdFlag.Free.Editable()));
        Mode.Put(' ' + Mode.YN(Host.EdRec.Quantity.Editable()) + Mode.YN(Host.EdRec.Quantity.Enabled()) + Mode.YN(Host.EdRec.Free.Editable()));
    end;

    local procedure ReadFirst(var Host: TestPage "LT PLS Card")
    begin
        Mode.Put(' ' + Mode.YN(Host.EdStatus.Quantity.Editable()) + Mode.YN(Host.EdStatus.Quantity.Enabled()) + Mode.YN(Host.EdStatus.Free.Editable()));
        Mode.Put(' ' + Mode.YN(Host.EdShown.Quantity.Editable()) + Mode.YN(Host.EdShown.Quantity.Enabled()) + Mode.YN(Host.EdShown.Free.Editable()));
    end;

    [ModalPageHandler]
    procedure PickHead(var Heads: TestPage "LT PLS Heads")
    begin
        Heads.Last();
        if Mode.Take() <> '' then
            Heads.First();
        Mode.Put('.');
        Heads.OK().Invoke();
    end;

    [Test]
    procedure PartStep_Card_Read_Off()
    var
        Host: TestPage "LT PLS Card";
    begin
        Initialize(false, false, 2);
        Host.OpenEdit();
        ReadCard(Host);
        Observer.Observe('reads', Mode.Take());
        Observer.Expect('reads', ' NYN NYN NYN');
        Observer.Verify();
    end;

    [Test]
    procedure PartStep_Card_Read_On()
    var
        Host: TestPage "LT PLS Card";
    begin
        Initialize(true, false, 2);
        Host.OpenEdit();
        ReadCard(Host);
        Observer.Observe('reads', Mode.Take());
        Observer.Expect('reads', ' NYN NYN YYY');
        Observer.Verify();
    end;

    [Test]
    procedure PartStep_Card_FindNext_Off()
    var
        Host: TestPage "LT PLS Card";
    begin
        Initialize(false, true, 2);
        Host.OpenEdit();
        Host.FindNextField(Host.No, 'H2');
        ReadCard(Host);
        Observer.Observe('reads', Mode.Take());
        Observer.Expect('reads', ' NYN YYY YYY');
        Observer.Verify();
    end;

    [Test]
    procedure PartStep_Card_FindNext_On()
    var
        Host: TestPage "LT PLS Card";
    begin
        Initialize(true, true, 2);
        Host.OpenEdit();
        Host.FindNextField(Host.No, 'H2');
        ReadCard(Host);
        Observer.Observe('reads', Mode.Take());
        Observer.Expect('reads', ' NYN NYN NYN');
        Observer.Verify();
    end;

    [Test]
    procedure PartStep_Card_FindNextBack_Off()
    var
        Host: TestPage "LT PLS Card";
    begin
        Initialize(false, true, 2);
        Host.OpenEdit();
        Host.FindNextField(Host.No, 'H2');
        Host.FindPreviousField(Host.No, 'H1');
        ReadCard(Host);
        Observer.Observe('reads', Mode.Take());
        Observer.Expect('reads', ' NYN NYN NYN');
        Observer.Verify();
    end;

    [Test]
    procedure PartStep_Card_FindNextBack_On()
    var
        Host: TestPage "LT PLS Card";
    begin
        Initialize(true, true, 2);
        Host.OpenEdit();
        Host.FindNextField(Host.No, 'H2');
        Host.FindPreviousField(Host.No, 'H1');
        ReadCard(Host);
        Observer.Observe('reads', Mode.Take());
        Observer.Expect('reads', ' NYN YYY YYY');
        Observer.Verify();
    end;

    [Test]
    procedure PartStep_Card_FindFirst_Off()
    var
        Host: TestPage "LT PLS Card";
    begin
        Initialize(false, true, 2);
        Host.OpenEdit();
        Host.FindFirstField(Host.No, 'H2');
        ReadCard(Host);
        Observer.Observe('reads', Mode.Take());
        Observer.Expect('reads', ' NYN YYY YYY');
        Observer.Verify();
    end;

    [Test]
    procedure PartStep_Card_FindFirst_On()
    var
        Host: TestPage "LT PLS Card";
    begin
        Initialize(true, true, 2);
        Host.OpenEdit();
        Host.FindFirstField(Host.No, 'H2');
        ReadCard(Host);
        Observer.Observe('reads', Mode.Take());
        Observer.Expect('reads', ' NYN NYN NYN');
        Observer.Verify();
    end;

    [Test]
    procedure PartStep_Card_FindFirstBack_Off()
    var
        Host: TestPage "LT PLS Card";
    begin
        Initialize(false, true, 2);
        Host.OpenEdit();
        Host.FindFirstField(Host.No, 'H2');
        Host.FindFirstField(Host.No, 'H1');
        ReadCard(Host);
        Observer.Observe('reads', Mode.Take());
        Observer.Expect('reads', ' NYN NYN NYN');
        Observer.Verify();
    end;

    [Test]
    procedure PartStep_Card_FindFirstBack_On()
    var
        Host: TestPage "LT PLS Card";
    begin
        Initialize(true, true, 2);
        Host.OpenEdit();
        Host.FindFirstField(Host.No, 'H2');
        Host.FindFirstField(Host.No, 'H1');
        ReadCard(Host);
        Observer.Observe('reads', Mode.Take());
        Observer.Expect('reads', ' NYN YYY YYY');
        Observer.Verify();
    end;

    [Test]
    procedure PartStep_Card_FindNextOver_Off()
    var
        Host: TestPage "LT PLS Card";
    begin
        Initialize(false, true, 3);
        Host.OpenEdit();
        Host.FindNextField(Host.No, 'H3');
        ReadCard(Host);
        Observer.Observe('reads', Mode.Take());
        Observer.Expect('reads', ' NYN NYN NYN');
        Observer.Verify();
    end;

    [Test]
    procedure PartStep_Card_FindNextOver_On()
    var
        Host: TestPage "LT PLS Card";
    begin
        Initialize(true, true, 3);
        Host.OpenEdit();
        Host.FindNextField(Host.No, 'H3');
        ReadCard(Host);
        Observer.Observe('reads', Mode.Take());
        Observer.Expect('reads', ' NYN YYY YYY');
        Observer.Verify();
    end;

    [Test]
    procedure PartStep_Card_FindFirstOver_Off()
    var
        Host: TestPage "LT PLS Card";
    begin
        Initialize(false, true, 3);
        Host.OpenEdit();
        Host.FindFirstField(Host.No, 'H3');
        ReadCard(Host);
        Observer.Observe('reads', Mode.Take());
        Observer.Expect('reads', ' NYN NYN NYN');
        Observer.Verify();
    end;

    [Test]
    procedure PartStep_Card_FindFirstOver_On()
    var
        Host: TestPage "LT PLS Card";
    begin
        Initialize(true, true, 3);
        Host.OpenEdit();
        Host.FindFirstField(Host.No, 'H3');
        ReadCard(Host);
        Observer.Observe('reads', Mode.Take());
        Observer.Expect('reads', ' NYN YYY YYY');
        Observer.Verify();
    end;

    [Test]
    procedure PartStep_Card_GoToKeyOver_Off()
    var
        Host: TestPage "LT PLS Card";
    begin
        Initialize(false, true, 3);
        Host.OpenEdit();
        Host.GoToKey('H3');
        ReadCard(Host);
        Observer.Observe('reads', Mode.Take());
        Observer.Expect('reads', ' NYN NYN NYN');
        Observer.Verify();
    end;

    [Test]
    procedure PartStep_Card_GoToKeyOver_On()
    var
        Host: TestPage "LT PLS Card";
    begin
        Initialize(true, true, 3);
        Host.OpenEdit();
        Host.GoToKey('H3');
        ReadCard(Host);
        Observer.Observe('reads', Mode.Take());
        Observer.Expect('reads', ' NYN YYY YYY');
        Observer.Verify();
    end;

    [Test]
    procedure PartStep_Card_LastOver_Off()
    var
        Host: TestPage "LT PLS Card";
    begin
        Initialize(false, true, 3);
        Host.OpenEdit();
        Host.Last();
        ReadCard(Host);
        Observer.Observe('reads', Mode.Take());
        Observer.Expect('reads', ' NYN NYN NYN');
        Observer.Verify();
    end;

    [Test]
    procedure PartStep_Card_LastOver_On()
    var
        Host: TestPage "LT PLS Card";
    begin
        Initialize(true, true, 3);
        Host.OpenEdit();
        Host.Last();
        ReadCard(Host);
        Observer.Observe('reads', Mode.Take());
        Observer.Expect('reads', ' NYN NYN YYY');
        Observer.Verify();
    end;

    [Test]
    procedure PartStep_Card_FindMiss_Off()
    var
        Host: TestPage "LT PLS Card";
    begin
        Initialize(false, true, 2);
        Host.OpenEdit();
        Mode.Put(Mode.YN(Host.FindNextField(Host.No, 'HX')));
        ReadCard(Host);
        Observer.Observe('reads', Mode.Take());
        Observer.Expect('reads', 'N NYN NYN NYN');
        Observer.Verify();
    end;

    [Test]
    procedure PartStep_Card_FindMiss_On()
    var
        Host: TestPage "LT PLS Card";
    begin
        Initialize(true, true, 2);
        Host.OpenEdit();
        Mode.Put(Mode.YN(Host.FindNextField(Host.No, 'HX')));
        ReadCard(Host);
        Observer.Observe('reads', Mode.Take());
        Observer.Expect('reads', 'N NYN YYY YYY');
        Observer.Verify();
    end;

    [Test]
    procedure PartStep_Card_Drill1_Off()
    var
        Host: TestPage "LT PLS Card";
    begin
        Initialize(false, false, 2);
        Host.OpenEdit();
        Host.DrillTurn.DrillDown();
        ReadCard(Host);
        Observer.Observe('reads', Mode.Take());
        Observer.Expect('reads', ' NYN YYY NYN');
        Observer.Verify();
    end;

    [Test]
    procedure PartStep_Card_Drill1_On()
    var
        Host: TestPage "LT PLS Card";
    begin
        Initialize(true, false, 2);
        Host.OpenEdit();
        Host.DrillTurn.DrillDown();
        ReadCard(Host);
        Observer.Observe('reads', Mode.Take());
        Observer.Expect('reads', ' NYN NYN YYY');
        Observer.Verify();
    end;

    [Test]
    procedure PartStep_Card_Drill2_Off()
    var
        Host: TestPage "LT PLS Card";
    begin
        Initialize(false, false, 2);
        Host.OpenEdit();
        Host.DrillTurn.DrillDown();
        Host.DrillTurn.DrillDown();
        ReadCard(Host);
        Observer.Observe('reads', Mode.Take());
        Observer.Expect('reads', ' NYN NYN NYN');
        Observer.Verify();
    end;

    [Test]
    procedure PartStep_Card_Drill2_On()
    var
        Host: TestPage "LT PLS Card";
    begin
        Initialize(true, false, 2);
        Host.OpenEdit();
        Host.DrillTurn.DrillDown();
        Host.DrillTurn.DrillDown();
        ReadCard(Host);
        Observer.Observe('reads', Mode.Take());
        Observer.Expect('reads', ' NYN YYY YYY');
        Observer.Verify();
    end;

    [Test]
    procedure PartStep_Card_DrillBoth_Off()
    var
        Host: TestPage "LT PLS Card";
    begin
        Initialize(false, false, 2);
        Host.OpenEdit();
        Host.DrillBoth.DrillDown();
        ReadCard(Host);
        Observer.Observe('reads', Mode.Take());
        Observer.Expect('reads', ' NYN NYN NYN');
        Observer.Verify();
    end;

    [Test]
    procedure PartStep_Card_DrillBoth_On()
    var
        Host: TestPage "LT PLS Card";
    begin
        Initialize(true, false, 2);
        Host.OpenEdit();
        Host.DrillBoth.DrillDown();
        ReadCard(Host);
        Observer.Observe('reads', Mode.Take());
        Observer.Expect('reads', ' NYN NYN YYY');
        Observer.Verify();
    end;

    [Test]
    procedure PartStep_Card_Assist1_Off()
    var
        Host: TestPage "LT PLS Card";
    begin
        Initialize(false, false, 2);
        Host.OpenEdit();
        Host.AssistTurn.AssistEdit();
        ReadCard(Host);
        Observer.Observe('reads', Mode.Take());
        Observer.Expect('reads', ' NYN YYY NYN');
        Observer.Verify();
    end;

    [Test]
    procedure PartStep_Card_Assist1_On()
    var
        Host: TestPage "LT PLS Card";
    begin
        Initialize(true, false, 2);
        Host.OpenEdit();
        Host.AssistTurn.AssistEdit();
        ReadCard(Host);
        Observer.Observe('reads', Mode.Take());
        Observer.Expect('reads', ' NYN NYN YYY');
        Observer.Verify();
    end;

    [Test]
    procedure PartStep_Card_Assist2_Off()
    var
        Host: TestPage "LT PLS Card";
    begin
        Initialize(false, false, 2);
        Host.OpenEdit();
        Host.AssistTurn.AssistEdit();
        Host.AssistTurn.AssistEdit();
        ReadCard(Host);
        Observer.Observe('reads', Mode.Take());
        Observer.Expect('reads', ' NYN NYN NYN');
        Observer.Verify();
    end;

    [Test]
    procedure PartStep_Card_Assist2_On()
    var
        Host: TestPage "LT PLS Card";
    begin
        Initialize(true, false, 2);
        Host.OpenEdit();
        Host.AssistTurn.AssistEdit();
        Host.AssistTurn.AssistEdit();
        ReadCard(Host);
        Observer.Observe('reads', Mode.Take());
        Observer.Expect('reads', ' NYN YYY YYY');
        Observer.Verify();
    end;

    [Test]
    procedure PartStep_Card_Look1_Off()
    var
        Host: TestPage "LT PLS Card";
    begin
        Initialize(false, false, 2);
        Host.OpenEdit();
        Host.LookTurn.Lookup();
        ReadCard(Host);
        Observer.Observe('reads', Mode.Take());
        Observer.Expect('reads', ' NYN YYY NYN');
        Observer.Verify();
    end;

    [Test]
    procedure PartStep_Card_Look1_On()
    var
        Host: TestPage "LT PLS Card";
    begin
        Initialize(true, false, 2);
        Host.OpenEdit();
        Host.LookTurn.Lookup();
        ReadCard(Host);
        Observer.Observe('reads', Mode.Take());
        Observer.Expect('reads', ' NYN NYN YYY');
        Observer.Verify();
    end;

    [Test]
    procedure PartStep_Card_Look2_Off()
    var
        Host: TestPage "LT PLS Card";
    begin
        Initialize(false, false, 2);
        Host.OpenEdit();
        Host.LookTurn.Lookup();
        Host.LookTurn.Lookup();
        ReadCard(Host);
        Observer.Observe('reads', Mode.Take());
        Observer.Expect('reads', ' NYN NYN NYN');
        Observer.Verify();
    end;

    [Test]
    procedure PartStep_Card_Look2_On()
    var
        Host: TestPage "LT PLS Card";
    begin
        Initialize(true, false, 2);
        Host.OpenEdit();
        Host.LookTurn.Lookup();
        Host.LookTurn.Lookup();
        ReadCard(Host);
        Observer.Observe('reads', Mode.Take());
        Observer.Expect('reads', ' NYN YYY YYY');
        Observer.Verify();
    end;

    [Test]
    procedure PartStep_Card_Pick1_Off()
    var
        Host: TestPage "LT PLS Card";
    begin
        Initialize(false, false, 2);
        Host.OpenEdit();
        Host.LookPick.Lookup();
        ReadCard(Host);
        Observer.Observe('reads', Mode.Take());
        Observer.Expect('reads', ' NYN YYY NYN');
        Observer.Verify();
    end;

    [Test]
    procedure PartStep_Card_Pick1_On()
    var
        Host: TestPage "LT PLS Card";
    begin
        Initialize(true, false, 2);
        Host.OpenEdit();
        Host.LookPick.Lookup();
        ReadCard(Host);
        Observer.Observe('reads', Mode.Take());
        Observer.Expect('reads', ' NYN NYN YYY');
        Observer.Verify();
    end;

    [Test]
    procedure PartStep_Card_Pick2_Off()
    var
        Host: TestPage "LT PLS Card";
    begin
        Initialize(false, false, 2);
        Host.OpenEdit();
        Host.LookPick.Lookup();
        Host.LookPick.Lookup();
        ReadCard(Host);
        Observer.Observe('reads', Mode.Take());
        Observer.Expect('reads', ' NYN NYN NYN');
        Observer.Verify();
    end;

    [Test]
    procedure PartStep_Card_Pick2_On()
    var
        Host: TestPage "LT PLS Card";
    begin
        Initialize(true, false, 2);
        Host.OpenEdit();
        Host.LookPick.Lookup();
        Host.LookPick.Lookup();
        ReadCard(Host);
        Observer.Observe('reads', Mode.Take());
        Observer.Expect('reads', ' NYN YYY YYY');
        Observer.Verify();
    end;

    [Test]
    procedure PartStep_Card_Set1_Off()
    var
        Host: TestPage "LT PLS Card";
    begin
        Initialize(false, false, 2);
        Host.OpenEdit();
        Host.LookSet.Lookup();
        ReadCard(Host);
        Observer.Observe('reads', Mode.Take());
        Observer.Expect('reads', ' NYN YYY NYN');
        Observer.Verify();
    end;

    [Test]
    procedure PartStep_Card_Set1_On()
    var
        Host: TestPage "LT PLS Card";
    begin
        Initialize(true, false, 2);
        Host.OpenEdit();
        Host.LookSet.Lookup();
        ReadCard(Host);
        Observer.Observe('reads', Mode.Take());
        Observer.Expect('reads', ' NYN NYN YYY');
        Observer.Verify();
    end;

    [Test]
    procedure PartStep_Card_Set2_Off()
    var
        Host: TestPage "LT PLS Card";
    begin
        Initialize(false, false, 2);
        Host.OpenEdit();
        Host.LookSet.Lookup();
        Host.LookSet.Lookup();
        ReadCard(Host);
        Observer.Observe('reads', Mode.Take());
        Observer.Expect('reads', ' NYN NYN NYN');
        Observer.Verify();
    end;

    [Test]
    procedure PartStep_Card_Set2_On()
    var
        Host: TestPage "LT PLS Card";
    begin
        Initialize(true, false, 2);
        Host.OpenEdit();
        Host.LookSet.Lookup();
        Host.LookSet.Lookup();
        ReadCard(Host);
        Observer.Observe('reads', Mode.Take());
        Observer.Expect('reads', ' NYN YYY YYY');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PickHead')]
    procedure PartStep_Card_Rel1_Off()
    var
        Host: TestPage "LT PLS Card";
    begin
        Initialize(false, false, 2);
        Host.OpenEdit();
        Host.RelSet.Lookup();
        ReadCard(Host);
        Observer.Observe('reads', Mode.Take());
        Observer.Expect('reads', '. NYN YYY NYN');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PickHead')]
    procedure PartStep_Card_Rel1_On()
    var
        Host: TestPage "LT PLS Card";
    begin
        Initialize(true, false, 2);
        Host.OpenEdit();
        Host.RelSet.Lookup();
        ReadCard(Host);
        Observer.Observe('reads', Mode.Take());
        Observer.Expect('reads', '. NYN NYN YYY');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PickHead')]
    procedure PartStep_Card_Rel2_Off()
    var
        Host: TestPage "LT PLS Card";
    begin
        Initialize(false, false, 2);
        Host.OpenEdit();
        Host.RelSet.Lookup();
        Host.RelSet.Lookup();
        ReadCard(Host);
        Observer.Observe('reads', Mode.Take());
        Observer.Expect('reads', '.. NYN NYN NYN');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PickHead')]
    procedure PartStep_Card_Rel2_On()
    var
        Host: TestPage "LT PLS Card";
    begin
        Initialize(true, false, 2);
        Host.OpenEdit();
        Host.RelSet.Lookup();
        Host.RelSet.Lookup();
        ReadCard(Host);
        Observer.Observe('reads', Mode.Take());
        Observer.Expect('reads', '.. NYN YYY YYY');
        Observer.Verify();
    end;

    [Test]
    procedure PartStep_Card_Tab1_Off()
    var
        Host: TestPage "LT PLS Card";
    begin
        Initialize(false, false, 2);
        Host.OpenEdit();
        Host.TabTurn.Lookup();
        ReadCard(Host);
        Observer.Observe('reads', Mode.Take());
        Observer.Expect('reads', ' NYN NYN YYY');
        Observer.Verify();
    end;

    [Test]
    procedure PartStep_Card_Tab1_On()
    var
        Host: TestPage "LT PLS Card";
    begin
        Initialize(true, false, 2);
        Host.OpenEdit();
        Host.TabTurn.Lookup();
        ReadCard(Host);
        Observer.Observe('reads', Mode.Take());
        Observer.Expect('reads', ' NYN NYN NYN');
        Observer.Verify();
    end;

    [Test]
    procedure PartStep_Card_Tab2_Off()
    var
        Host: TestPage "LT PLS Card";
    begin
        Initialize(false, false, 2);
        Host.OpenEdit();
        Host.TabTurn.Lookup();
        Host.TabTurn.Lookup();
        ReadCard(Host);
        Observer.Observe('reads', Mode.Take());
        Observer.Expect('reads', ' NYN NYN NYN');
        Observer.Verify();
    end;

    [Test]
    procedure PartStep_Card_Tab2_On()
    var
        Host: TestPage "LT PLS Card";
    begin
        Initialize(true, false, 2);
        Host.OpenEdit();
        Host.TabTurn.Lookup();
        Host.TabTurn.Lookup();
        ReadCard(Host);
        Observer.Observe('reads', Mode.Take());
        Observer.Expect('reads', ' NYN NYN YYY');
        Observer.Verify();
    end;

    [Test]
    procedure PartStep_Card_Filter1_Off()
    var
        Host: TestPage "LT PLS Card";
    begin
        Initialize(false, true, 2);
        Host.OpenEdit();
        Host.Filter.SetFilter("No.", 'H2');
        ReadCard(Host);
        Observer.Observe('reads', Mode.Take());
        Observer.Expect('reads', ' NYN YYY YYY');
        Observer.Verify();
    end;

    [Test]
    procedure PartStep_Card_Filter1_On()
    var
        Host: TestPage "LT PLS Card";
    begin
        Initialize(true, true, 2);
        Host.OpenEdit();
        Host.Filter.SetFilter("No.", 'H2');
        ReadCard(Host);
        Observer.Observe('reads', Mode.Take());
        Observer.Expect('reads', ' NYN NYN NYN');
        Observer.Verify();
    end;

    [Test]
    procedure PartStep_Card_Filter2_Off()
    var
        Host: TestPage "LT PLS Card";
    begin
        Initialize(false, true, 2);
        Host.OpenEdit();
        Host.Filter.SetFilter("No.", 'H2');
        Host.Filter.SetFilter("No.", 'H1');
        ReadCard(Host);
        Observer.Observe('reads', Mode.Take());
        Observer.Expect('reads', ' NYN NYN NYN');
        Observer.Verify();
    end;

    [Test]
    procedure PartStep_Card_Filter2_On()
    var
        Host: TestPage "LT PLS Card";
    begin
        Initialize(true, true, 2);
        Host.OpenEdit();
        Host.Filter.SetFilter("No.", 'H2');
        Host.Filter.SetFilter("No.", 'H1');
        ReadCard(Host);
        Observer.Observe('reads', Mode.Take());
        Observer.Expect('reads', ' NYN YYY YYY');
        Observer.Verify();
    end;

    [Test]
    procedure PartStep_Card_NewBack_Off()
    var
        Host: TestPage "LT PLS Card";
    begin
        Initialize(false, true, 2);
        Host.OpenEdit();
        Host.New();
        Host.GoToKey('H1');
        ReadCard(Host);
        Observer.Observe('reads', Mode.Take());
        Observer.Expect('reads', ' NYN NYN NYN');
        Observer.Verify();
    end;

    [Test]
    procedure PartStep_Card_NewBack_On()
    var
        Host: TestPage "LT PLS Card";
    begin
        Initialize(true, true, 2);
        Host.OpenEdit();
        Host.New();
        Host.GoToKey('H1');
        ReadCard(Host);
        Observer.Observe('reads', Mode.Take());
        Observer.Expect('reads', ' NYN YYY YYY');
        Observer.Verify();
    end;

    [Test]
    procedure PartStep_Card_ActBoth_Off()
    var
        Host: TestPage "LT PLS Card";
    begin
        Initialize(false, false, 2);
        Host.OpenEdit();
        Host.TurnBoth.Invoke();
        ReadCard(Host);
        Observer.Observe('reads', Mode.Take());
        Observer.Expect('reads', ' NYN NYN NYN');
        Observer.Verify();
    end;

    [Test]
    procedure PartStep_Card_ActBoth_On()
    var
        Host: TestPage "LT PLS Card";
    begin
        Initialize(true, false, 2);
        Host.OpenEdit();
        Host.TurnBoth.Invoke();
        ReadCard(Host);
        Observer.Observe('reads', Mode.Take());
        Observer.Expect('reads', ' NYN NYN YYY');
        Observer.Verify();
    end;

    [Test]
    procedure PartStep_Card_RecordOver_Off()
    var
        Row: Record "LT PLS Head";
        Host: TestPage "LT PLS Card";
    begin
        Initialize(false, true, 3);
        Host.OpenEdit();
        Row.Get('H3');
        Host.GoToRecord(Row);
        ReadCard(Host);
        Observer.Observe('reads', Mode.Take());
        Observer.Expect('reads', ' NYN NYN NYN');
        Observer.Verify();
    end;

    [Test]
    procedure PartStep_Card_RecordOver_On()
    var
        Row: Record "LT PLS Head";
        Host: TestPage "LT PLS Card";
    begin
        Initialize(true, true, 3);
        Host.OpenEdit();
        Row.Get('H3');
        Host.GoToRecord(Row);
        ReadCard(Host);
        Observer.Observe('reads', Mode.Take());
        Observer.Expect('reads', ' NYN YYY YYY');
        Observer.Verify();
    end;

    [Test]
    procedure PartStep_Card_RecordBack_Off()
    var
        Row: Record "LT PLS Head";
        Host: TestPage "LT PLS Card";
    begin
        Initialize(false, true, 2);
        Host.OpenEdit();
        Row.Get('H2');
        Host.GoToRecord(Row);
        Row.Get('H1');
        Host.GoToRecord(Row);
        ReadCard(Host);
        Observer.Observe('reads', Mode.Take());
        Observer.Expect('reads', ' NYN NYN NYN');
        Observer.Verify();
    end;

    [Test]
    procedure PartStep_Card_RecordBack_On()
    var
        Row: Record "LT PLS Head";
        Host: TestPage "LT PLS Card";
    begin
        Initialize(true, true, 2);
        Host.OpenEdit();
        Row.Get('H2');
        Host.GoToRecord(Row);
        Row.Get('H1');
        Host.GoToRecord(Row);
        ReadCard(Host);
        Observer.Observe('reads', Mode.Take());
        Observer.Expect('reads', ' NYN YYY YYY');
        Observer.Verify();
    end;

    [Test]
    procedure PartStep_Card_RecordMiss_Off()
    var
        Row: Record "LT PLS Head";
        Host: TestPage "LT PLS Card";
    begin
        Initialize(false, true, 2);
        Host.OpenEdit();
        Row."No." := 'HX';
        Mode.Put(Mode.YN(Host.GoToRecord(Row)));
        ReadCard(Host);
        Observer.Observe('reads', Mode.Take());
        Observer.Expect('reads', 'N NYN NYN NYN');
        Observer.Verify();
    end;

    [Test]
    procedure PartStep_Card_RecordMiss_On()
    var
        Row: Record "LT PLS Head";
        Host: TestPage "LT PLS Card";
    begin
        Initialize(true, true, 2);
        Host.OpenEdit();
        Row."No." := 'HX';
        Mode.Put(Mode.YN(Host.GoToRecord(Row)));
        ReadCard(Host);
        Observer.Observe('reads', Mode.Take());
        Observer.Expect('reads', 'N NYN YYY YYY');
        Observer.Verify();
    end;

    [Test]
    procedure PartStep_Card_GoToKeyMiss_Off()
    var
        Host: TestPage "LT PLS Card";
    begin
        Initialize(false, true, 2);
        Host.OpenEdit();
        Mode.Put(Mode.YN(Host.GoToKey('HX')));
        ReadCard(Host);
        Observer.Observe('reads', Mode.Take());
        Observer.Expect('reads', 'N NYN NYN NYN');
        Observer.Verify();
    end;

    [Test]
    procedure PartStep_Card_GoToKeyMiss_On()
    var
        Host: TestPage "LT PLS Card";
    begin
        Initialize(true, true, 2);
        Host.OpenEdit();
        Mode.Put(Mode.YN(Host.GoToKey('HX')));
        ReadCard(Host);
        Observer.Observe('reads', Mode.Take());
        Observer.Expect('reads', 'N NYN YYY YYY');
        Observer.Verify();
    end;

    [Test]
    procedure PartStep_Card_FindPrevOver_Off()
    var
        Host: TestPage "LT PLS Card";
    begin
        Initialize(false, true, 3);
        Host.OpenEdit();
        Host.Last();
        Host.FindPreviousField(Host.No, 'H1');
        ReadCard(Host);
        Observer.Observe('reads', Mode.Take());
        Observer.Expect('reads', ' NYN NYN NYN');
        Observer.Verify();
    end;

    [Test]
    procedure PartStep_Card_FindPrevOver_On()
    var
        Host: TestPage "LT PLS Card";
    begin
        Initialize(true, true, 3);
        Host.OpenEdit();
        Host.Last();
        Host.FindPreviousField(Host.No, 'H1');
        ReadCard(Host);
        Observer.Observe('reads', Mode.Take());
        Observer.Expect('reads', ' NYN YYY YYY');
        Observer.Verify();
    end;

    [Test]
    procedure PartStep_Card_GoToKeyUpOver_Off()
    var
        Host: TestPage "LT PLS Card";
    begin
        Initialize(false, true, 3);
        Host.OpenEdit();
        Host.Last();
        Host.GoToKey('H1');
        ReadCard(Host);
        Observer.Observe('reads', Mode.Take());
        Observer.Expect('reads', ' NYN NYN NYN');
        Observer.Verify();
    end;

    [Test]
    procedure PartStep_Card_GoToKeyUpOver_On()
    var
        Host: TestPage "LT PLS Card";
    begin
        Initialize(true, true, 3);
        Host.OpenEdit();
        Host.Last();
        Host.GoToKey('H1');
        ReadCard(Host);
        Observer.Observe('reads', Mode.Take());
        Observer.Expect('reads', ' NYN NYN YYY');
        Observer.Verify();
    end;

    [Test]
    procedure PartStep_Card_ValueBack_Off()
    var
        Host: TestPage "LT PLS Card";
    begin
        Initialize(false, false, 2);
        Host.OpenEdit();
        Host.LookSet.Value := 'A';
        Host.LookSet.Value := 'B';
        ReadCard(Host);
        Observer.Observe('reads', Mode.Take());
        Observer.Expect('reads', ' NYN NYN NYN');
        Observer.Verify();
    end;

    [Test]
    procedure PartStep_Card_ValueBack_On()
    var
        Host: TestPage "LT PLS Card";
    begin
        Initialize(true, false, 2);
        Host.OpenEdit();
        Host.LookSet.Value := 'A';
        Host.LookSet.Value := 'B';
        ReadCard(Host);
        Observer.Observe('reads', Mode.Take());
        Observer.Expect('reads', ' NYN YYY YYY');
        Observer.Verify();
    end;

    [Test]
    procedure PartStep_Card_Value1_Off()
    var
        Host: TestPage "LT PLS Card";
    begin
        Initialize(false, false, 2);
        Host.OpenEdit();
        Host.LookSet.Value := 'A';
        ReadCard(Host);
        Observer.Observe('reads', Mode.Take());
        Observer.Expect('reads', ' NYN YYY NYN');
        Observer.Verify();
    end;

    [Test]
    procedure PartStep_Card_Value1_On()
    var
        Host: TestPage "LT PLS Card";
    begin
        Initialize(true, false, 2);
        Host.OpenEdit();
        Host.LookSet.Value := 'A';
        ReadCard(Host);
        Observer.Observe('reads', Mode.Take());
        Observer.Expect('reads', ' NYN NYN YYY');
        Observer.Verify();
    end;

    [Test]
    procedure PartFirst_Card_Read()
    var
        Host: TestPage "LT PLS Card";
    begin
        Initialize(false, false, 1);
        Host.OpenEdit();
        ReadFirst(Host);
        Observer.Observe('reads', Mode.Take());
        Observer.Expect('reads', ' NYN NYN');
        Observer.Verify();
    end;

    [Test]
    procedure PartFirst_Card_Reopen()
    var
        Host: TestPage "LT PLS Card";
    begin
        Initialize(false, false, 1);
        Host.OpenEdit();
        Host.Reopen.Invoke();
        ReadFirst(Host);
        Observer.Observe('reads', Mode.Take());
        Observer.Expect('reads', ' YYY YYY');
        Observer.Verify();
    end;

    [Test]
    procedure PartFirst_Card_ReadReopen()
    var
        Host: TestPage "LT PLS Card";
    begin
        Initialize(false, false, 1);
        Host.OpenEdit();
        ReadFirst(Host);
        Host.Reopen.Invoke();
        ReadFirst(Host);
        Observer.Observe('reads', Mode.Take());
        Observer.Expect('reads', ' NYN NYN YYY YYY');
        Observer.Verify();
    end;

    [Test]
    procedure PartFirst_Card_OpenRow()
    var
        Host: TestPage "LT PLS Card";
    begin
        Initialize(false, false, 1);
        SetStatusOpen();
        Host.OpenEdit();
        ReadFirst(Host);
        Host.Reopen.Invoke();
        ReadFirst(Host);
        Observer.Observe('reads', Mode.Take());
        Observer.Expect('reads', ' NYN NYN NYN NYN');
        Observer.Verify();
    end;

    local procedure ReadDocument(var Host: TestPage "LT PLS Document")
    begin
        Mode.Put(' ' + Mode.YN(Host.Plain.Quantity.Editable()) + Mode.YN(Host.Plain.Quantity.Enabled()) + Mode.YN(Host.Plain.Free.Editable()));
        Mode.Put(' ' + Mode.YN(Host.EdFlag.Quantity.Editable()) + Mode.YN(Host.EdFlag.Quantity.Enabled()) + Mode.YN(Host.EdFlag.Free.Editable()));
        Mode.Put(' ' + Mode.YN(Host.EdRec.Quantity.Editable()) + Mode.YN(Host.EdRec.Quantity.Enabled()) + Mode.YN(Host.EdRec.Free.Editable()));
    end;

    local procedure ReadFirstDocument(var Host: TestPage "LT PLS Document")
    begin
        Mode.Put(' ' + Mode.YN(Host.EdStatus.Quantity.Editable()) + Mode.YN(Host.EdStatus.Quantity.Enabled()) + Mode.YN(Host.EdStatus.Free.Editable()));
        Mode.Put(' ' + Mode.YN(Host.EdShown.Quantity.Editable()) + Mode.YN(Host.EdShown.Quantity.Enabled()) + Mode.YN(Host.EdShown.Free.Editable()));
    end;

    [Test]
    procedure PartStep_Document_Read_Off()
    var
        Host: TestPage "LT PLS Document";
    begin
        Initialize(false, false, 2);
        Host.OpenEdit();
        ReadDocument(Host);
        Observer.Observe('reads', Mode.Take());
        Observer.Expect('reads', ' NYN NYN NYN');
        Observer.Verify();
    end;

    [Test]
    procedure PartStep_Document_Read_On()
    var
        Host: TestPage "LT PLS Document";
    begin
        Initialize(true, false, 2);
        Host.OpenEdit();
        ReadDocument(Host);
        Observer.Observe('reads', Mode.Take());
        Observer.Expect('reads', ' NYN NYN YYY');
        Observer.Verify();
    end;

    [Test]
    procedure PartStep_Document_FindNext_Off()
    var
        Host: TestPage "LT PLS Document";
    begin
        Initialize(false, true, 2);
        Host.OpenEdit();
        Host.FindNextField(Host.No, 'H2');
        ReadDocument(Host);
        Observer.Observe('reads', Mode.Take());
        Observer.Expect('reads', ' NYN YYY YYY');
        Observer.Verify();
    end;

    [Test]
    procedure PartStep_Document_FindNext_On()
    var
        Host: TestPage "LT PLS Document";
    begin
        Initialize(true, true, 2);
        Host.OpenEdit();
        Host.FindNextField(Host.No, 'H2');
        ReadDocument(Host);
        Observer.Observe('reads', Mode.Take());
        Observer.Expect('reads', ' NYN NYN NYN');
        Observer.Verify();
    end;

    [Test]
    procedure PartStep_Document_FindNextBack_Off()
    var
        Host: TestPage "LT PLS Document";
    begin
        Initialize(false, true, 2);
        Host.OpenEdit();
        Host.FindNextField(Host.No, 'H2');
        Host.FindPreviousField(Host.No, 'H1');
        ReadDocument(Host);
        Observer.Observe('reads', Mode.Take());
        Observer.Expect('reads', ' NYN NYN NYN');
        Observer.Verify();
    end;

    [Test]
    procedure PartStep_Document_FindNextBack_On()
    var
        Host: TestPage "LT PLS Document";
    begin
        Initialize(true, true, 2);
        Host.OpenEdit();
        Host.FindNextField(Host.No, 'H2');
        Host.FindPreviousField(Host.No, 'H1');
        ReadDocument(Host);
        Observer.Observe('reads', Mode.Take());
        Observer.Expect('reads', ' NYN YYY YYY');
        Observer.Verify();
    end;

    [Test]
    procedure PartStep_Document_FindFirst_Off()
    var
        Host: TestPage "LT PLS Document";
    begin
        Initialize(false, true, 2);
        Host.OpenEdit();
        Host.FindFirstField(Host.No, 'H2');
        ReadDocument(Host);
        Observer.Observe('reads', Mode.Take());
        Observer.Expect('reads', ' NYN YYY YYY');
        Observer.Verify();
    end;

    [Test]
    procedure PartStep_Document_FindFirst_On()
    var
        Host: TestPage "LT PLS Document";
    begin
        Initialize(true, true, 2);
        Host.OpenEdit();
        Host.FindFirstField(Host.No, 'H2');
        ReadDocument(Host);
        Observer.Observe('reads', Mode.Take());
        Observer.Expect('reads', ' NYN NYN NYN');
        Observer.Verify();
    end;

    [Test]
    procedure PartStep_Document_FindFirstBack_Off()
    var
        Host: TestPage "LT PLS Document";
    begin
        Initialize(false, true, 2);
        Host.OpenEdit();
        Host.FindFirstField(Host.No, 'H2');
        Host.FindFirstField(Host.No, 'H1');
        ReadDocument(Host);
        Observer.Observe('reads', Mode.Take());
        Observer.Expect('reads', ' NYN NYN NYN');
        Observer.Verify();
    end;

    [Test]
    procedure PartStep_Document_FindFirstBack_On()
    var
        Host: TestPage "LT PLS Document";
    begin
        Initialize(true, true, 2);
        Host.OpenEdit();
        Host.FindFirstField(Host.No, 'H2');
        Host.FindFirstField(Host.No, 'H1');
        ReadDocument(Host);
        Observer.Observe('reads', Mode.Take());
        Observer.Expect('reads', ' NYN YYY YYY');
        Observer.Verify();
    end;

    [Test]
    procedure PartStep_Document_FindNextOver_Off()
    var
        Host: TestPage "LT PLS Document";
    begin
        Initialize(false, true, 3);
        Host.OpenEdit();
        Host.FindNextField(Host.No, 'H3');
        ReadDocument(Host);
        Observer.Observe('reads', Mode.Take());
        Observer.Expect('reads', ' NYN NYN NYN');
        Observer.Verify();
    end;

    [Test]
    procedure PartStep_Document_FindNextOver_On()
    var
        Host: TestPage "LT PLS Document";
    begin
        Initialize(true, true, 3);
        Host.OpenEdit();
        Host.FindNextField(Host.No, 'H3');
        ReadDocument(Host);
        Observer.Observe('reads', Mode.Take());
        Observer.Expect('reads', ' NYN YYY YYY');
        Observer.Verify();
    end;

    [Test]
    procedure PartStep_Document_FindFirstOver_Off()
    var
        Host: TestPage "LT PLS Document";
    begin
        Initialize(false, true, 3);
        Host.OpenEdit();
        Host.FindFirstField(Host.No, 'H3');
        ReadDocument(Host);
        Observer.Observe('reads', Mode.Take());
        Observer.Expect('reads', ' NYN NYN NYN');
        Observer.Verify();
    end;

    [Test]
    procedure PartStep_Document_FindFirstOver_On()
    var
        Host: TestPage "LT PLS Document";
    begin
        Initialize(true, true, 3);
        Host.OpenEdit();
        Host.FindFirstField(Host.No, 'H3');
        ReadDocument(Host);
        Observer.Observe('reads', Mode.Take());
        Observer.Expect('reads', ' NYN YYY YYY');
        Observer.Verify();
    end;

    [Test]
    procedure PartStep_Document_GoToKeyOver_Off()
    var
        Host: TestPage "LT PLS Document";
    begin
        Initialize(false, true, 3);
        Host.OpenEdit();
        Host.GoToKey('H3');
        ReadDocument(Host);
        Observer.Observe('reads', Mode.Take());
        Observer.Expect('reads', ' NYN NYN NYN');
        Observer.Verify();
    end;

    [Test]
    procedure PartStep_Document_GoToKeyOver_On()
    var
        Host: TestPage "LT PLS Document";
    begin
        Initialize(true, true, 3);
        Host.OpenEdit();
        Host.GoToKey('H3');
        ReadDocument(Host);
        Observer.Observe('reads', Mode.Take());
        Observer.Expect('reads', ' NYN YYY YYY');
        Observer.Verify();
    end;

    [Test]
    procedure PartStep_Document_LastOver_Off()
    var
        Host: TestPage "LT PLS Document";
    begin
        Initialize(false, true, 3);
        Host.OpenEdit();
        Host.Last();
        ReadDocument(Host);
        Observer.Observe('reads', Mode.Take());
        Observer.Expect('reads', ' NYN NYN NYN');
        Observer.Verify();
    end;

    [Test]
    procedure PartStep_Document_LastOver_On()
    var
        Host: TestPage "LT PLS Document";
    begin
        Initialize(true, true, 3);
        Host.OpenEdit();
        Host.Last();
        ReadDocument(Host);
        Observer.Observe('reads', Mode.Take());
        Observer.Expect('reads', ' NYN NYN YYY');
        Observer.Verify();
    end;

    [Test]
    procedure PartStep_Document_FindMiss_Off()
    var
        Host: TestPage "LT PLS Document";
    begin
        Initialize(false, true, 2);
        Host.OpenEdit();
        Mode.Put(Mode.YN(Host.FindNextField(Host.No, 'HX')));
        ReadDocument(Host);
        Observer.Observe('reads', Mode.Take());
        Observer.Expect('reads', 'N NYN NYN NYN');
        Observer.Verify();
    end;

    [Test]
    procedure PartStep_Document_FindMiss_On()
    var
        Host: TestPage "LT PLS Document";
    begin
        Initialize(true, true, 2);
        Host.OpenEdit();
        Mode.Put(Mode.YN(Host.FindNextField(Host.No, 'HX')));
        ReadDocument(Host);
        Observer.Observe('reads', Mode.Take());
        Observer.Expect('reads', 'N NYN YYY YYY');
        Observer.Verify();
    end;

    [Test]
    procedure PartStep_Document_Drill1_Off()
    var
        Host: TestPage "LT PLS Document";
    begin
        Initialize(false, false, 2);
        Host.OpenEdit();
        Host.DrillTurn.DrillDown();
        ReadDocument(Host);
        Observer.Observe('reads', Mode.Take());
        Observer.Expect('reads', ' NYN YYY NYN');
        Observer.Verify();
    end;

    [Test]
    procedure PartStep_Document_Drill1_On()
    var
        Host: TestPage "LT PLS Document";
    begin
        Initialize(true, false, 2);
        Host.OpenEdit();
        Host.DrillTurn.DrillDown();
        ReadDocument(Host);
        Observer.Observe('reads', Mode.Take());
        Observer.Expect('reads', ' NYN NYN YYY');
        Observer.Verify();
    end;

    [Test]
    procedure PartStep_Document_Drill2_Off()
    var
        Host: TestPage "LT PLS Document";
    begin
        Initialize(false, false, 2);
        Host.OpenEdit();
        Host.DrillTurn.DrillDown();
        Host.DrillTurn.DrillDown();
        ReadDocument(Host);
        Observer.Observe('reads', Mode.Take());
        Observer.Expect('reads', ' NYN NYN NYN');
        Observer.Verify();
    end;

    [Test]
    procedure PartStep_Document_Drill2_On()
    var
        Host: TestPage "LT PLS Document";
    begin
        Initialize(true, false, 2);
        Host.OpenEdit();
        Host.DrillTurn.DrillDown();
        Host.DrillTurn.DrillDown();
        ReadDocument(Host);
        Observer.Observe('reads', Mode.Take());
        Observer.Expect('reads', ' NYN YYY YYY');
        Observer.Verify();
    end;

    [Test]
    procedure PartStep_Document_DrillBoth_Off()
    var
        Host: TestPage "LT PLS Document";
    begin
        Initialize(false, false, 2);
        Host.OpenEdit();
        Host.DrillBoth.DrillDown();
        ReadDocument(Host);
        Observer.Observe('reads', Mode.Take());
        Observer.Expect('reads', ' NYN NYN NYN');
        Observer.Verify();
    end;

    [Test]
    procedure PartStep_Document_DrillBoth_On()
    var
        Host: TestPage "LT PLS Document";
    begin
        Initialize(true, false, 2);
        Host.OpenEdit();
        Host.DrillBoth.DrillDown();
        ReadDocument(Host);
        Observer.Observe('reads', Mode.Take());
        Observer.Expect('reads', ' NYN NYN YYY');
        Observer.Verify();
    end;

    [Test]
    procedure PartStep_Document_Assist1_Off()
    var
        Host: TestPage "LT PLS Document";
    begin
        Initialize(false, false, 2);
        Host.OpenEdit();
        Host.AssistTurn.AssistEdit();
        ReadDocument(Host);
        Observer.Observe('reads', Mode.Take());
        Observer.Expect('reads', ' NYN YYY NYN');
        Observer.Verify();
    end;

    [Test]
    procedure PartStep_Document_Assist1_On()
    var
        Host: TestPage "LT PLS Document";
    begin
        Initialize(true, false, 2);
        Host.OpenEdit();
        Host.AssistTurn.AssistEdit();
        ReadDocument(Host);
        Observer.Observe('reads', Mode.Take());
        Observer.Expect('reads', ' NYN NYN YYY');
        Observer.Verify();
    end;

    [Test]
    procedure PartStep_Document_Assist2_Off()
    var
        Host: TestPage "LT PLS Document";
    begin
        Initialize(false, false, 2);
        Host.OpenEdit();
        Host.AssistTurn.AssistEdit();
        Host.AssistTurn.AssistEdit();
        ReadDocument(Host);
        Observer.Observe('reads', Mode.Take());
        Observer.Expect('reads', ' NYN NYN NYN');
        Observer.Verify();
    end;

    [Test]
    procedure PartStep_Document_Assist2_On()
    var
        Host: TestPage "LT PLS Document";
    begin
        Initialize(true, false, 2);
        Host.OpenEdit();
        Host.AssistTurn.AssistEdit();
        Host.AssistTurn.AssistEdit();
        ReadDocument(Host);
        Observer.Observe('reads', Mode.Take());
        Observer.Expect('reads', ' NYN YYY YYY');
        Observer.Verify();
    end;

    [Test]
    procedure PartStep_Document_Look1_Off()
    var
        Host: TestPage "LT PLS Document";
    begin
        Initialize(false, false, 2);
        Host.OpenEdit();
        Host.LookTurn.Lookup();
        ReadDocument(Host);
        Observer.Observe('reads', Mode.Take());
        Observer.Expect('reads', ' NYN YYY NYN');
        Observer.Verify();
    end;

    [Test]
    procedure PartStep_Document_Look1_On()
    var
        Host: TestPage "LT PLS Document";
    begin
        Initialize(true, false, 2);
        Host.OpenEdit();
        Host.LookTurn.Lookup();
        ReadDocument(Host);
        Observer.Observe('reads', Mode.Take());
        Observer.Expect('reads', ' NYN NYN YYY');
        Observer.Verify();
    end;

    [Test]
    procedure PartStep_Document_Look2_Off()
    var
        Host: TestPage "LT PLS Document";
    begin
        Initialize(false, false, 2);
        Host.OpenEdit();
        Host.LookTurn.Lookup();
        Host.LookTurn.Lookup();
        ReadDocument(Host);
        Observer.Observe('reads', Mode.Take());
        Observer.Expect('reads', ' NYN NYN NYN');
        Observer.Verify();
    end;

    [Test]
    procedure PartStep_Document_Look2_On()
    var
        Host: TestPage "LT PLS Document";
    begin
        Initialize(true, false, 2);
        Host.OpenEdit();
        Host.LookTurn.Lookup();
        Host.LookTurn.Lookup();
        ReadDocument(Host);
        Observer.Observe('reads', Mode.Take());
        Observer.Expect('reads', ' NYN YYY YYY');
        Observer.Verify();
    end;

    [Test]
    procedure PartStep_Document_Pick1_Off()
    var
        Host: TestPage "LT PLS Document";
    begin
        Initialize(false, false, 2);
        Host.OpenEdit();
        Host.LookPick.Lookup();
        ReadDocument(Host);
        Observer.Observe('reads', Mode.Take());
        Observer.Expect('reads', ' NYN YYY NYN');
        Observer.Verify();
    end;

    [Test]
    procedure PartStep_Document_Pick1_On()
    var
        Host: TestPage "LT PLS Document";
    begin
        Initialize(true, false, 2);
        Host.OpenEdit();
        Host.LookPick.Lookup();
        ReadDocument(Host);
        Observer.Observe('reads', Mode.Take());
        Observer.Expect('reads', ' NYN NYN YYY');
        Observer.Verify();
    end;

    [Test]
    procedure PartStep_Document_Pick2_Off()
    var
        Host: TestPage "LT PLS Document";
    begin
        Initialize(false, false, 2);
        Host.OpenEdit();
        Host.LookPick.Lookup();
        Host.LookPick.Lookup();
        ReadDocument(Host);
        Observer.Observe('reads', Mode.Take());
        Observer.Expect('reads', ' NYN NYN NYN');
        Observer.Verify();
    end;

    [Test]
    procedure PartStep_Document_Pick2_On()
    var
        Host: TestPage "LT PLS Document";
    begin
        Initialize(true, false, 2);
        Host.OpenEdit();
        Host.LookPick.Lookup();
        Host.LookPick.Lookup();
        ReadDocument(Host);
        Observer.Observe('reads', Mode.Take());
        Observer.Expect('reads', ' NYN YYY YYY');
        Observer.Verify();
    end;

    [Test]
    procedure PartStep_Document_Set1_Off()
    var
        Host: TestPage "LT PLS Document";
    begin
        Initialize(false, false, 2);
        Host.OpenEdit();
        Host.LookSet.Lookup();
        ReadDocument(Host);
        Observer.Observe('reads', Mode.Take());
        Observer.Expect('reads', ' NYN YYY NYN');
        Observer.Verify();
    end;

    [Test]
    procedure PartStep_Document_Set1_On()
    var
        Host: TestPage "LT PLS Document";
    begin
        Initialize(true, false, 2);
        Host.OpenEdit();
        Host.LookSet.Lookup();
        ReadDocument(Host);
        Observer.Observe('reads', Mode.Take());
        Observer.Expect('reads', ' NYN NYN YYY');
        Observer.Verify();
    end;

    [Test]
    procedure PartStep_Document_Set2_Off()
    var
        Host: TestPage "LT PLS Document";
    begin
        Initialize(false, false, 2);
        Host.OpenEdit();
        Host.LookSet.Lookup();
        Host.LookSet.Lookup();
        ReadDocument(Host);
        Observer.Observe('reads', Mode.Take());
        Observer.Expect('reads', ' NYN NYN NYN');
        Observer.Verify();
    end;

    [Test]
    procedure PartStep_Document_Set2_On()
    var
        Host: TestPage "LT PLS Document";
    begin
        Initialize(true, false, 2);
        Host.OpenEdit();
        Host.LookSet.Lookup();
        Host.LookSet.Lookup();
        ReadDocument(Host);
        Observer.Observe('reads', Mode.Take());
        Observer.Expect('reads', ' NYN YYY YYY');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PickHead')]
    procedure PartStep_Document_Rel1_Off()
    var
        Host: TestPage "LT PLS Document";
    begin
        Initialize(false, false, 2);
        Host.OpenEdit();
        Host.RelSet.Lookup();
        ReadDocument(Host);
        Observer.Observe('reads', Mode.Take());
        Observer.Expect('reads', '. NYN YYY NYN');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PickHead')]
    procedure PartStep_Document_Rel1_On()
    var
        Host: TestPage "LT PLS Document";
    begin
        Initialize(true, false, 2);
        Host.OpenEdit();
        Host.RelSet.Lookup();
        ReadDocument(Host);
        Observer.Observe('reads', Mode.Take());
        Observer.Expect('reads', '. NYN NYN YYY');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PickHead')]
    procedure PartStep_Document_Rel2_Off()
    var
        Host: TestPage "LT PLS Document";
    begin
        Initialize(false, false, 2);
        Host.OpenEdit();
        Host.RelSet.Lookup();
        Host.RelSet.Lookup();
        ReadDocument(Host);
        Observer.Observe('reads', Mode.Take());
        Observer.Expect('reads', '.. NYN NYN NYN');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PickHead')]
    procedure PartStep_Document_Rel2_On()
    var
        Host: TestPage "LT PLS Document";
    begin
        Initialize(true, false, 2);
        Host.OpenEdit();
        Host.RelSet.Lookup();
        Host.RelSet.Lookup();
        ReadDocument(Host);
        Observer.Observe('reads', Mode.Take());
        Observer.Expect('reads', '.. NYN YYY YYY');
        Observer.Verify();
    end;

    [Test]
    procedure PartStep_Document_Tab1_Off()
    var
        Host: TestPage "LT PLS Document";
    begin
        Initialize(false, false, 2);
        Host.OpenEdit();
        Host.TabTurn.Lookup();
        ReadDocument(Host);
        Observer.Observe('reads', Mode.Take());
        Observer.Expect('reads', ' NYN NYN YYY');
        Observer.Verify();
    end;

    [Test]
    procedure PartStep_Document_Tab1_On()
    var
        Host: TestPage "LT PLS Document";
    begin
        Initialize(true, false, 2);
        Host.OpenEdit();
        Host.TabTurn.Lookup();
        ReadDocument(Host);
        Observer.Observe('reads', Mode.Take());
        Observer.Expect('reads', ' NYN NYN NYN');
        Observer.Verify();
    end;

    [Test]
    procedure PartStep_Document_Tab2_Off()
    var
        Host: TestPage "LT PLS Document";
    begin
        Initialize(false, false, 2);
        Host.OpenEdit();
        Host.TabTurn.Lookup();
        Host.TabTurn.Lookup();
        ReadDocument(Host);
        Observer.Observe('reads', Mode.Take());
        Observer.Expect('reads', ' NYN NYN NYN');
        Observer.Verify();
    end;

    [Test]
    procedure PartStep_Document_Tab2_On()
    var
        Host: TestPage "LT PLS Document";
    begin
        Initialize(true, false, 2);
        Host.OpenEdit();
        Host.TabTurn.Lookup();
        Host.TabTurn.Lookup();
        ReadDocument(Host);
        Observer.Observe('reads', Mode.Take());
        Observer.Expect('reads', ' NYN NYN YYY');
        Observer.Verify();
    end;

    [Test]
    procedure PartStep_Document_Filter1_Off()
    var
        Host: TestPage "LT PLS Document";
    begin
        Initialize(false, true, 2);
        Host.OpenEdit();
        Host.Filter.SetFilter("No.", 'H2');
        ReadDocument(Host);
        Observer.Observe('reads', Mode.Take());
        Observer.Expect('reads', ' NYN YYY YYY');
        Observer.Verify();
    end;

    [Test]
    procedure PartStep_Document_Filter1_On()
    var
        Host: TestPage "LT PLS Document";
    begin
        Initialize(true, true, 2);
        Host.OpenEdit();
        Host.Filter.SetFilter("No.", 'H2');
        ReadDocument(Host);
        Observer.Observe('reads', Mode.Take());
        Observer.Expect('reads', ' NYN NYN NYN');
        Observer.Verify();
    end;

    [Test]
    procedure PartStep_Document_Filter2_Off()
    var
        Host: TestPage "LT PLS Document";
    begin
        Initialize(false, true, 2);
        Host.OpenEdit();
        Host.Filter.SetFilter("No.", 'H2');
        Host.Filter.SetFilter("No.", 'H1');
        ReadDocument(Host);
        Observer.Observe('reads', Mode.Take());
        Observer.Expect('reads', ' NYN NYN NYN');
        Observer.Verify();
    end;

    [Test]
    procedure PartStep_Document_Filter2_On()
    var
        Host: TestPage "LT PLS Document";
    begin
        Initialize(true, true, 2);
        Host.OpenEdit();
        Host.Filter.SetFilter("No.", 'H2');
        Host.Filter.SetFilter("No.", 'H1');
        ReadDocument(Host);
        Observer.Observe('reads', Mode.Take());
        Observer.Expect('reads', ' NYN YYY YYY');
        Observer.Verify();
    end;

    [Test]
    procedure PartStep_Document_NewBack_Off()
    var
        Host: TestPage "LT PLS Document";
    begin
        Initialize(false, true, 2);
        Host.OpenEdit();
        Host.New();
        Host.GoToKey('H1');
        ReadDocument(Host);
        Observer.Observe('reads', Mode.Take());
        Observer.Expect('reads', ' NYN NYN NYN');
        Observer.Verify();
    end;

    [Test]
    procedure PartStep_Document_NewBack_On()
    var
        Host: TestPage "LT PLS Document";
    begin
        Initialize(true, true, 2);
        Host.OpenEdit();
        Host.New();
        Host.GoToKey('H1');
        ReadDocument(Host);
        Observer.Observe('reads', Mode.Take());
        Observer.Expect('reads', ' NYN YYY YYY');
        Observer.Verify();
    end;

    [Test]
    procedure PartStep_Document_ActBoth_Off()
    var
        Host: TestPage "LT PLS Document";
    begin
        Initialize(false, false, 2);
        Host.OpenEdit();
        Host.TurnBoth.Invoke();
        ReadDocument(Host);
        Observer.Observe('reads', Mode.Take());
        Observer.Expect('reads', ' NYN NYN NYN');
        Observer.Verify();
    end;

    [Test]
    procedure PartStep_Document_ActBoth_On()
    var
        Host: TestPage "LT PLS Document";
    begin
        Initialize(true, false, 2);
        Host.OpenEdit();
        Host.TurnBoth.Invoke();
        ReadDocument(Host);
        Observer.Observe('reads', Mode.Take());
        Observer.Expect('reads', ' NYN NYN YYY');
        Observer.Verify();
    end;

    [Test]
    procedure PartStep_Document_RecordOver_Off()
    var
        Row: Record "LT PLS Head";
        Host: TestPage "LT PLS Document";
    begin
        Initialize(false, true, 3);
        Host.OpenEdit();
        Row.Get('H3');
        Host.GoToRecord(Row);
        ReadDocument(Host);
        Observer.Observe('reads', Mode.Take());
        Observer.Expect('reads', ' NYN NYN NYN');
        Observer.Verify();
    end;

    [Test]
    procedure PartStep_Document_RecordOver_On()
    var
        Row: Record "LT PLS Head";
        Host: TestPage "LT PLS Document";
    begin
        Initialize(true, true, 3);
        Host.OpenEdit();
        Row.Get('H3');
        Host.GoToRecord(Row);
        ReadDocument(Host);
        Observer.Observe('reads', Mode.Take());
        Observer.Expect('reads', ' NYN YYY YYY');
        Observer.Verify();
    end;

    [Test]
    procedure PartStep_Document_RecordBack_Off()
    var
        Row: Record "LT PLS Head";
        Host: TestPage "LT PLS Document";
    begin
        Initialize(false, true, 2);
        Host.OpenEdit();
        Row.Get('H2');
        Host.GoToRecord(Row);
        Row.Get('H1');
        Host.GoToRecord(Row);
        ReadDocument(Host);
        Observer.Observe('reads', Mode.Take());
        Observer.Expect('reads', ' NYN NYN NYN');
        Observer.Verify();
    end;

    [Test]
    procedure PartStep_Document_RecordBack_On()
    var
        Row: Record "LT PLS Head";
        Host: TestPage "LT PLS Document";
    begin
        Initialize(true, true, 2);
        Host.OpenEdit();
        Row.Get('H2');
        Host.GoToRecord(Row);
        Row.Get('H1');
        Host.GoToRecord(Row);
        ReadDocument(Host);
        Observer.Observe('reads', Mode.Take());
        Observer.Expect('reads', ' NYN YYY YYY');
        Observer.Verify();
    end;

    [Test]
    procedure PartStep_Document_RecordMiss_Off()
    var
        Row: Record "LT PLS Head";
        Host: TestPage "LT PLS Document";
    begin
        Initialize(false, true, 2);
        Host.OpenEdit();
        Row."No." := 'HX';
        Mode.Put(Mode.YN(Host.GoToRecord(Row)));
        ReadDocument(Host);
        Observer.Observe('reads', Mode.Take());
        Observer.Expect('reads', 'N NYN NYN NYN');
        Observer.Verify();
    end;

    [Test]
    procedure PartStep_Document_RecordMiss_On()
    var
        Row: Record "LT PLS Head";
        Host: TestPage "LT PLS Document";
    begin
        Initialize(true, true, 2);
        Host.OpenEdit();
        Row."No." := 'HX';
        Mode.Put(Mode.YN(Host.GoToRecord(Row)));
        ReadDocument(Host);
        Observer.Observe('reads', Mode.Take());
        Observer.Expect('reads', 'N NYN YYY YYY');
        Observer.Verify();
    end;

    [Test]
    procedure PartStep_Document_GoToKeyMiss_Off()
    var
        Host: TestPage "LT PLS Document";
    begin
        Initialize(false, true, 2);
        Host.OpenEdit();
        Mode.Put(Mode.YN(Host.GoToKey('HX')));
        ReadDocument(Host);
        Observer.Observe('reads', Mode.Take());
        Observer.Expect('reads', 'N NYN NYN NYN');
        Observer.Verify();
    end;

    [Test]
    procedure PartStep_Document_GoToKeyMiss_On()
    var
        Host: TestPage "LT PLS Document";
    begin
        Initialize(true, true, 2);
        Host.OpenEdit();
        Mode.Put(Mode.YN(Host.GoToKey('HX')));
        ReadDocument(Host);
        Observer.Observe('reads', Mode.Take());
        Observer.Expect('reads', 'N NYN YYY YYY');
        Observer.Verify();
    end;

    [Test]
    procedure PartStep_Document_FindPrevOver_Off()
    var
        Host: TestPage "LT PLS Document";
    begin
        Initialize(false, true, 3);
        Host.OpenEdit();
        Host.Last();
        Host.FindPreviousField(Host.No, 'H1');
        ReadDocument(Host);
        Observer.Observe('reads', Mode.Take());
        Observer.Expect('reads', ' NYN NYN NYN');
        Observer.Verify();
    end;

    [Test]
    procedure PartStep_Document_FindPrevOver_On()
    var
        Host: TestPage "LT PLS Document";
    begin
        Initialize(true, true, 3);
        Host.OpenEdit();
        Host.Last();
        Host.FindPreviousField(Host.No, 'H1');
        ReadDocument(Host);
        Observer.Observe('reads', Mode.Take());
        Observer.Expect('reads', ' NYN YYY YYY');
        Observer.Verify();
    end;

    [Test]
    procedure PartStep_Document_GoToKeyUpOver_Off()
    var
        Host: TestPage "LT PLS Document";
    begin
        Initialize(false, true, 3);
        Host.OpenEdit();
        Host.Last();
        Host.GoToKey('H1');
        ReadDocument(Host);
        Observer.Observe('reads', Mode.Take());
        Observer.Expect('reads', ' NYN NYN NYN');
        Observer.Verify();
    end;

    [Test]
    procedure PartStep_Document_GoToKeyUpOver_On()
    var
        Host: TestPage "LT PLS Document";
    begin
        Initialize(true, true, 3);
        Host.OpenEdit();
        Host.Last();
        Host.GoToKey('H1');
        ReadDocument(Host);
        Observer.Observe('reads', Mode.Take());
        Observer.Expect('reads', ' NYN NYN YYY');
        Observer.Verify();
    end;

    [Test]
    procedure PartStep_Document_ValueBack_Off()
    var
        Host: TestPage "LT PLS Document";
    begin
        Initialize(false, false, 2);
        Host.OpenEdit();
        Host.LookSet.Value := 'A';
        Host.LookSet.Value := 'B';
        ReadDocument(Host);
        Observer.Observe('reads', Mode.Take());
        Observer.Expect('reads', ' NYN NYN NYN');
        Observer.Verify();
    end;

    [Test]
    procedure PartStep_Document_ValueBack_On()
    var
        Host: TestPage "LT PLS Document";
    begin
        Initialize(true, false, 2);
        Host.OpenEdit();
        Host.LookSet.Value := 'A';
        Host.LookSet.Value := 'B';
        ReadDocument(Host);
        Observer.Observe('reads', Mode.Take());
        Observer.Expect('reads', ' NYN YYY YYY');
        Observer.Verify();
    end;

    [Test]
    procedure PartStep_Document_Value1_Off()
    var
        Host: TestPage "LT PLS Document";
    begin
        Initialize(false, false, 2);
        Host.OpenEdit();
        Host.LookSet.Value := 'A';
        ReadDocument(Host);
        Observer.Observe('reads', Mode.Take());
        Observer.Expect('reads', ' NYN YYY NYN');
        Observer.Verify();
    end;

    [Test]
    procedure PartStep_Document_Value1_On()
    var
        Host: TestPage "LT PLS Document";
    begin
        Initialize(true, false, 2);
        Host.OpenEdit();
        Host.LookSet.Value := 'A';
        ReadDocument(Host);
        Observer.Observe('reads', Mode.Take());
        Observer.Expect('reads', ' NYN NYN YYY');
        Observer.Verify();
    end;

    [Test]
    procedure PartFirst_Document_Read()
    var
        Host: TestPage "LT PLS Document";
    begin
        Initialize(false, false, 1);
        Host.OpenEdit();
        ReadFirstDocument(Host);
        Observer.Observe('reads', Mode.Take());
        Observer.Expect('reads', ' NYN NYN');
        Observer.Verify();
    end;

    [Test]
    procedure PartFirst_Document_Reopen()
    var
        Host: TestPage "LT PLS Document";
    begin
        Initialize(false, false, 1);
        Host.OpenEdit();
        Host.Reopen.Invoke();
        ReadFirstDocument(Host);
        Observer.Observe('reads', Mode.Take());
        Observer.Expect('reads', ' YYY YYY');
        Observer.Verify();
    end;

    [Test]
    procedure PartFirst_Document_ReadReopen()
    var
        Host: TestPage "LT PLS Document";
    begin
        Initialize(false, false, 1);
        Host.OpenEdit();
        ReadFirstDocument(Host);
        Host.Reopen.Invoke();
        ReadFirstDocument(Host);
        Observer.Observe('reads', Mode.Take());
        Observer.Expect('reads', ' NYN NYN YYY YYY');
        Observer.Verify();
    end;

    [Test]
    procedure PartFirst_Document_OpenRow()
    var
        Host: TestPage "LT PLS Document";
    begin
        Initialize(false, false, 1);
        SetStatusOpen();
        Host.OpenEdit();
        ReadFirstDocument(Host);
        Host.Reopen.Invoke();
        ReadFirstDocument(Host);
        Observer.Observe('reads', Mode.Take());
        Observer.Expect('reads', ' NYN NYN NYN NYN');
        Observer.Verify();
    end;

}
