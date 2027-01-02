// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testfilter/testfilter-setfilter-method
// Scope: in-scope
// local object: the part's own refill (Reset, DeleteAll, Insert, SetRange and CurrPage.Update(false)) called from a Card host's
//   OnAfterGetRecord and from its action is what is under test
// Fixtures used: shared Assert (60021); own tables 79070-79072 and 79081, pages 79073-79076, 79082 and 79083, test codeunit 79077
// Probe (al-runner issue 10256, follow-up of PartRefillTestFilter.al): a Card host whose OnAfterGetRecord and whose action call a
//   procedure of its ListPart on a temporary table. The procedure resets the part's Rec, deletes every row, inserts one row per
//   component (WHEEL at line 10000, SADDLE at 20000), filters Rec on the host's item and ends with CurrPage.Update(false). The
//   test filters the part on Component No. with Filter.SetFilter and calls First() before the action, invokes the action, sets
//   the same filter again and calls First() and reads the row. Cells: the host opened with OpenEdit and with OpenView; without
//   the test's filter and First() before the action (the control); and a part whose rows carry the round that inserted them
//   (the host's OnAfterGetRecord counts its calls and inserts that count, the action inserts 100), so the row First() finds
//   after the action tells the rows the part showed before it from the action's refill and from a later OnAfterGetRecord's.
//   Results are `name=Found:Component No.` (and `:Round`). First() finds the filtered row in every cell; on the Round Card the
//   row before the action is round 2 (OnAfterGetRecord's second call) and after it round 5: neither the row the part showed
//   before the action nor the action's own refill (100), but the refill of the host's OnAfterGetRecord calls after the action.
//   On the Round Card, read at each step: right after Invoke() the part already shows round 5 (the same row, refreshed), and
//   so after the new Filter.SetFilter and after First(). Neighbors of the held view, with OpenEdit: the held row is the view's
//   first row (filter WHEEL before and after: WHEEL round 5); another filter after the action (SADDLE, then WHEEL: WHEEL round
//   5); First() after the action without a new filter (WHEEL round 5, and GetFilter is blank: the part's Rec.Reset() dropped
//   the test's filter). A write to the held row before the action, on the Select Card (the Round Card over a part with an
//   editable Selected): with OpenEdit Selected is editable and reads Yes, and after the action the filtered row is round 5
//   with Selected No (the refill dropped the change); with OpenView Selected is not editable, SetValue raises no error and
//   reads Yes, and after the action the row is again round 5 with Selected No. The same neighbors on the Card itself, with
//   OpenEdit: the held row first (WHEEL before and after: WHEEL), another filter after the action (SADDLE, then WHEEL:
//   WHEEL), First() without a new filter (WHEEL, GetFilter blank); and a write to the held row before the action (SetValue
//   SEAT on Component No., with OpenEdit and with OpenView): Component No. is editable with OpenEdit and not with OpenView,
//   SetValue raises no error on either and reads SEAT, and after the action the filtered row is SADDLE again.
//   Measured on a local BC of each version the corpus CI requires, with that CI's builds, compiler and test runners.
// Fact (host steps in place of the action, host rows KIT and NUT, OpenEdit and OpenView alike). Asserted from the observe run
//   of this pull request on BC 27.5 and 28.5, which agree; its 29.0 leg lost its runner, so the run of these assertions is the
//   first measurement on 29.0.
//   "LT PFU Card": First() finds SADDLE before and after GoToKey (to NUT, or to KIT, the row it shows), Next, Previous and a
//   filter on the host (NUT or KIT). The host then shows NUT after GoToKey(NUT), Next and the NUT filter, KIT after the others.
//   "LT PFU Round Card", round before and after: GoToKey(NUT) 2 and 4; GoToKey(KIT) 2 and 3; Next 2 and 3; Previous (from NUT) 3
//   and 4; either host filter 2 and 3. So each of these runs the refill, and the part shows it.
//   "LT PFU Select Card" gives the same rounds, with Selected Yes before the step and No after it; so does GoToRecord to the row
//   it shows (2 and 3).
//   SetValue(KIT2) on the host "No." raises no error, the host still reads KIT, and the round (and Selected Yes) stay: no
//   refill.
//   Round Card, first read after the action (round 5) or after GoToRecord (round 3) with no Value() since before the step:
//   AsInteger() and AssertEquals() see that round; a failing AssertEquals names it and has the code TestAssertEquals.
// Not measured: these steps on a trapped Page variable Run() or a static Page.Run; whether "LT PFU Card" refills at all (its
//   rows carry no round, so its cells hold the same values with or without a refill); whether the SetValue on "No." wrote
//   anything; AssertEquals on "Component No." reads SADDLE with or without the refill.
// BC versions: 27, 28, 29
table 79070 "LT PFU Host"
{
    DataClassification = CustomerContent;

    fields
    {
        field(1; "No."; Code[20])
        {
            DataClassification = CustomerContent;
        }
    }

    keys
    {
        key(PK; "No.")
        {
            Clustered = true;
        }
    }
}

table 79071 "LT PFU Line"
{
    DataClassification = CustomerContent;

    fields
    {
        field(1; "Item No."; Code[20])
        {
            DataClassification = CustomerContent;
        }
        field(2; "Line No."; Integer)
        {
            DataClassification = CustomerContent;
        }
        field(3; "Component No."; Code[20])
        {
            DataClassification = CustomerContent;
        }
    }

    keys
    {
        key(PK; "Item No.", "Line No.")
        {
            Clustered = true;
        }
    }
}

table 79072 "LT PFU Round Line"
{
    DataClassification = CustomerContent;

    fields
    {
        field(1; "Item No."; Code[20])
        {
            DataClassification = CustomerContent;
        }
        field(2; "Line No."; Integer)
        {
            DataClassification = CustomerContent;
        }
        field(3; "Component No."; Code[20])
        {
            DataClassification = CustomerContent;
        }
        field(4; Round; Integer)
        {
            DataClassification = CustomerContent;
        }
    }

    keys
    {
        key(PK; "Item No.", "Line No.")
        {
            Clustered = true;
        }
    }
}

page 79073 "LT PFU Lines"
{
    PageType = ListPart;
    SourceTable = "LT PFU Line";
    SourceTableTemporary = true;
    InsertAllowed = false;
    DeleteAllowed = false;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("Line No."; Rec."Line No.")
                {
                    ApplicationArea = All;
                }
                field("Component No."; Rec."Component No.")
                {
                    ApplicationArea = All;
                }
            }
        }
    }

    procedure Refill(ItemNo: Code[20])
    begin
        Rec.Reset();
        Rec.DeleteAll();
        AddLine(ItemNo, 10000, 'WHEEL');
        AddLine(ItemNo, 20000, 'SADDLE');
        Rec.SetRange("Item No.", ItemNo);
        CurrPage.Update(false);
    end;

    local procedure AddLine(ItemNo: Code[20]; LineNo: Integer; ComponentNo: Code[20])
    begin
        Rec.Init();
        Rec."Item No." := ItemNo;
        Rec."Line No." := LineNo;
        Rec."Component No." := ComponentNo;
        Rec.Insert();
    end;
}

page 79074 "LT PFU Card"
{
    PageType = Card;
    SourceTable = "LT PFU Host";
    ApplicationArea = All;
    UsageCategory = Administration;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("No."; Rec."No.")
                {
                    ApplicationArea = All;
                }
            }
            part(Lines; "LT PFU Lines")
            {
                ApplicationArea = All;
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(UpdateLines)
            {
                ApplicationArea = All;
                Caption = 'Update';

                trigger OnAction()
                begin
                    CurrPage.Lines.Page.Refill(Rec."No.");
                end;
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        CurrPage.Lines.Page.Refill(Rec."No.");
    end;
}

page 79075 "LT PFU Round Lines"
{
    PageType = ListPart;
    SourceTable = "LT PFU Round Line";
    SourceTableTemporary = true;
    InsertAllowed = false;
    DeleteAllowed = false;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("Line No."; Rec."Line No.")
                {
                    ApplicationArea = All;
                }
                field("Component No."; Rec."Component No.")
                {
                    ApplicationArea = All;
                }
                field(Round; Rec.Round)
                {
                    ApplicationArea = All;
                }
            }
        }
    }

    procedure Refill(ItemNo: Code[20]; NewRound: Integer)
    begin
        Rec.Reset();
        Rec.DeleteAll();
        AddLine(ItemNo, 10000, 'WHEEL', NewRound);
        AddLine(ItemNo, 20000, 'SADDLE', NewRound);
        Rec.SetRange("Item No.", ItemNo);
        CurrPage.Update(false);
    end;

    local procedure AddLine(ItemNo: Code[20]; LineNo: Integer; ComponentNo: Code[20]; NewRound: Integer)
    begin
        Rec.Init();
        Rec."Item No." := ItemNo;
        Rec."Line No." := LineNo;
        Rec."Component No." := ComponentNo;
        Rec.Round := NewRound;
        Rec.Insert();
    end;
}

page 79076 "LT PFU Round Card"
{
    PageType = Card;
    SourceTable = "LT PFU Host";
    ApplicationArea = All;
    UsageCategory = Administration;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("No."; Rec."No.")
                {
                    ApplicationArea = All;
                }
            }
            part(Lines; "LT PFU Round Lines")
            {
                ApplicationArea = All;
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(UpdateLines)
            {
                ApplicationArea = All;
                Caption = 'Update';

                trigger OnAction()
                begin
                    CurrPage.Lines.Page.Refill(Rec."No.", 100);
                end;
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        Reads += 1;
        CurrPage.Lines.Page.Refill(Rec."No.", Reads);
    end;

    var
        Reads: Integer;
}

table 79081 "LT PFU Select Line"
{
    DataClassification = CustomerContent;

    fields
    {
        field(1; "Item No."; Code[20])
        {
            DataClassification = CustomerContent;
        }
        field(2; "Line No."; Integer)
        {
            DataClassification = CustomerContent;
        }
        field(3; "Component No."; Code[20])
        {
            DataClassification = CustomerContent;
        }
        field(4; Round; Integer)
        {
            DataClassification = CustomerContent;
        }
        field(5; Selected; Boolean)
        {
            DataClassification = CustomerContent;
        }
    }

    keys
    {
        key(PK; "Item No.", "Line No.")
        {
            Clustered = true;
        }
    }
}

page 79082 "LT PFU Select Lines"
{
    PageType = ListPart;
    SourceTable = "LT PFU Select Line";
    SourceTableTemporary = true;
    InsertAllowed = false;
    DeleteAllowed = false;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("Line No."; Rec."Line No.")
                {
                    ApplicationArea = All;
                    Editable = false;
                }
                field("Component No."; Rec."Component No.")
                {
                    ApplicationArea = All;
                    Editable = false;
                }
                field(Round; Rec.Round)
                {
                    ApplicationArea = All;
                    Editable = false;
                }
                field(Selected; Rec.Selected)
                {
                    ApplicationArea = All;
                }
            }
        }
    }

    procedure Refill(ItemNo: Code[20]; NewRound: Integer)
    begin
        Rec.Reset();
        Rec.DeleteAll();
        AddLine(ItemNo, 10000, 'WHEEL', NewRound);
        AddLine(ItemNo, 20000, 'SADDLE', NewRound);
        Rec.SetRange("Item No.", ItemNo);
        CurrPage.Update(false);
    end;

    local procedure AddLine(ItemNo: Code[20]; LineNo: Integer; ComponentNo: Code[20]; NewRound: Integer)
    begin
        Rec.Init();
        Rec."Item No." := ItemNo;
        Rec."Line No." := LineNo;
        Rec."Component No." := ComponentNo;
        Rec.Round := NewRound;
        Rec.Insert();
    end;
}

page 79083 "LT PFU Select Card"
{
    PageType = Card;
    SourceTable = "LT PFU Host";
    ApplicationArea = All;
    UsageCategory = Administration;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("No."; Rec."No.")
                {
                    ApplicationArea = All;
                }
            }
            part(Lines; "LT PFU Select Lines")
            {
                ApplicationArea = All;
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(UpdateLines)
            {
                ApplicationArea = All;
                Caption = 'Update';

                trigger OnAction()
                begin
                    CurrPage.Lines.Page.Refill(Rec."No.", 100);
                end;
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        Reads += 1;
        CurrPage.Lines.Page.Refill(Rec."No.", Reads);
    end;

    var
        Reads: Integer;
}

codeunit 79077 "LT PFU Tests"
{
    Subtype = Test;

    var
        Assert: Codeunit Assert;

    local procedure Initialize()
    var
        Host: Record "LT PFU Host";
        Line: Record "LT PFU Line";
        RoundLine: Record "LT PFU Round Line";
        SelectLine: Record "LT PFU Select Line";
    begin
        Host.DeleteAll();
        Line.DeleteAll();
        RoundLine.DeleteAll();
        SelectLine.DeleteAll();
        Host."No." := 'KIT';
        Host.Insert();
    end;

    local procedure Fact(Name: Text; Found: Boolean; ComponentNo: Text): Text
    begin
        if Found then
            exit(Name + '=T:' + ComponentNo + ';');
        exit(Name + '=F:' + ComponentNo + ';');
    end;

    [Test]
    procedure CardPartRefill_FilterBeforeActionOpenEdit_FirstFindsFilteredRow()
    var
        Host: Record "LT PFU Host";
        Card: TestPage "LT PFU Card";
        Found: Boolean;
        Seen: Text;
    begin
        Initialize();
        Host.Get('KIT');
        Card.OpenEdit();
        Card.GoToRecord(Host);
        Card.Lines.Filter.SetFilter("Component No.", 'SADDLE');
        Found := Card.Lines.First();
        Seen := Fact('before', Found, Card.Lines."Component No.".Value());
        Card.UpdateLines.Invoke();
        Card.Lines.Filter.SetFilter("Component No.", 'SADDLE');
        Found := Card.Lines.First();
        Seen += Fact('after', Found, Card.Lines."Component No.".Value());
        Card.Close();
        Assert.AreEqual('before=T:SADDLE;after=T:SADDLE;', Seen, 'the filtered row before and after the action');
    end;

    [Test]
    procedure CardPartRefill_FilterBeforeActionOpenView_FirstFindsFilteredRow()
    var
        Host: Record "LT PFU Host";
        Card: TestPage "LT PFU Card";
        Found: Boolean;
        Seen: Text;
    begin
        Initialize();
        Host.Get('KIT');
        Card.OpenView();
        Card.GoToRecord(Host);
        Card.Lines.Filter.SetFilter("Component No.", 'SADDLE');
        Found := Card.Lines.First();
        Seen := Fact('before', Found, Card.Lines."Component No.".Value());
        Card.UpdateLines.Invoke();
        Card.Lines.Filter.SetFilter("Component No.", 'SADDLE');
        Found := Card.Lines.First();
        Seen += Fact('after', Found, Card.Lines."Component No.".Value());
        Card.Close();
        Assert.AreEqual('before=T:SADDLE;after=T:SADDLE;', Seen, 'the filtered row before and after the action');
    end;

    [Test]
    procedure CardPartRefill_NoFilterBeforeActionOpenEdit_FirstFindsFilteredRow()
    var
        Host: Record "LT PFU Host";
        Card: TestPage "LT PFU Card";
        Found: Boolean;
        Seen: Text;
    begin
        Initialize();
        Host.Get('KIT');
        Card.OpenEdit();
        Card.GoToRecord(Host);
        Card.UpdateLines.Invoke();
        Card.Lines.Filter.SetFilter("Component No.", 'SADDLE');
        Found := Card.Lines.First();
        Seen := Fact('after', Found, Card.Lines."Component No.".Value());
        Card.Close();
        Assert.AreEqual('after=T:SADDLE;', Seen, 'the filtered row after the action');
    end;

    [Test]
    procedure CardPartRefill_RoundsFilterBeforeActionOpenEdit_FirstFindsRefilledRow()
    var
        Host: Record "LT PFU Host";
        Card: TestPage "LT PFU Round Card";
        Found: Boolean;
        Seen: Text;
    begin
        Initialize();
        Host.Get('KIT');
        Card.OpenEdit();
        Card.GoToRecord(Host);
        Card.Lines.Filter.SetFilter("Component No.", 'SADDLE');
        Found := Card.Lines.First();
        Seen := Fact('before', Found, Card.Lines."Component No.".Value() + ':' + Card.Lines.Round.Value());
        Card.UpdateLines.Invoke();
        Card.Lines.Filter.SetFilter("Component No.", 'SADDLE');
        Found := Card.Lines.First();
        Seen += Fact('after', Found, Card.Lines."Component No.".Value() + ':' + Card.Lines.Round.Value());
        Card.Close();
        Assert.AreEqual('before=T:SADDLE:2;after=T:SADDLE:5;', Seen, 'the filtered row before and after the action');
    end;

    [Test]
    procedure CardPartRefill_RoundsFilterBeforeActionOpenView_FirstFindsRefilledRow()
    var
        Host: Record "LT PFU Host";
        Card: TestPage "LT PFU Round Card";
        Found: Boolean;
        Seen: Text;
    begin
        Initialize();
        Host.Get('KIT');
        Card.OpenView();
        Card.GoToRecord(Host);
        Card.Lines.Filter.SetFilter("Component No.", 'SADDLE');
        Found := Card.Lines.First();
        Seen := Fact('before', Found, Card.Lines."Component No.".Value() + ':' + Card.Lines.Round.Value());
        Card.UpdateLines.Invoke();
        Card.Lines.Filter.SetFilter("Component No.", 'SADDLE');
        Found := Card.Lines.First();
        Seen += Fact('after', Found, Card.Lines."Component No.".Value() + ':' + Card.Lines.Round.Value());
        Card.Close();
        Assert.AreEqual('before=T:SADDLE:2;after=T:SADDLE:5;', Seen, 'the filtered row before and after the action');
    end;

    [Test]
    procedure CardPartRefill_RoundsNoFilterBeforeActionOpenEdit_FirstFindsRefilledRow()
    var
        Host: Record "LT PFU Host";
        Card: TestPage "LT PFU Round Card";
        Found: Boolean;
        Seen: Text;
    begin
        Initialize();
        Host.Get('KIT');
        Card.OpenEdit();
        Card.GoToRecord(Host);
        Card.UpdateLines.Invoke();
        Card.Lines.Filter.SetFilter("Component No.", 'SADDLE');
        Found := Card.Lines.First();
        Seen := Fact('after', Found, Card.Lines."Component No.".Value() + ':' + Card.Lines.Round.Value());
        Card.Close();
        Assert.AreEqual('after=T:SADDLE:5;', Seen, 'the filtered row after the action');
    end;

    [Test]
    procedure CardPartRefill_RoundsReadAtEachStep_RoundAfterInvokeFilterAndFirst()
    var
        Host: Record "LT PFU Host";
        Card: TestPage "LT PFU Round Card";
        Seen: Text;
    begin
        Initialize();
        Host.Get('KIT');
        Card.OpenEdit();
        Card.GoToRecord(Host);
        Card.Lines.Filter.SetFilter("Component No.", 'SADDLE');
        Card.Lines.First();
        Seen := 'first=' + Card.Lines."Component No.".Value() + ':' + Card.Lines.Round.Value() + ';';
        Card.UpdateLines.Invoke();
        Seen += 'invoke=' + Card.Lines."Component No.".Value() + ':' + Card.Lines.Round.Value() + ';';
        Card.Lines.Filter.SetFilter("Component No.", 'SADDLE');
        Seen += 'filter=' + Card.Lines."Component No.".Value() + ':' + Card.Lines.Round.Value() + ';';
        Card.Lines.First();
        Seen += 'again=' + Card.Lines."Component No.".Value() + ':' + Card.Lines.Round.Value() + ';';
        Card.Close();
        Assert.AreEqual('first=SADDLE:2;invoke=SADDLE:5;filter=SADDLE:5;again=SADDLE:5;', Seen, 'the row the part shows at each step');
    end;

    [Test]
    procedure CardPartRefill_RoundsHeldRowFirstInView_FirstFindsRefilledRow()
    var
        Host: Record "LT PFU Host";
        Card: TestPage "LT PFU Round Card";
        Found: Boolean;
        Seen: Text;
    begin
        Initialize();
        Host.Get('KIT');
        Card.OpenEdit();
        Card.GoToRecord(Host);
        Card.Lines.Filter.SetFilter("Component No.", 'WHEEL');
        Found := Card.Lines.First();
        Seen := Fact('before', Found, Card.Lines."Component No.".Value() + ':' + Card.Lines.Round.Value());
        Card.UpdateLines.Invoke();
        Card.Lines.Filter.SetFilter("Component No.", 'WHEEL');
        Found := Card.Lines.First();
        Seen += Fact('after', Found, Card.Lines."Component No.".Value() + ':' + Card.Lines.Round.Value());
        Card.Close();
        Assert.AreEqual('before=T:WHEEL:2;after=T:WHEEL:5;', Seen, 'the filtered row before and after the action');
    end;

    [Test]
    procedure CardPartRefill_RoundsOtherFilterAfterAction_FirstFindsRefilledRow()
    var
        Host: Record "LT PFU Host";
        Card: TestPage "LT PFU Round Card";
        Found: Boolean;
        Seen: Text;
    begin
        Initialize();
        Host.Get('KIT');
        Card.OpenEdit();
        Card.GoToRecord(Host);
        Card.Lines.Filter.SetFilter("Component No.", 'SADDLE');
        Found := Card.Lines.First();
        Seen := Fact('before', Found, Card.Lines."Component No.".Value() + ':' + Card.Lines.Round.Value());
        Card.UpdateLines.Invoke();
        Card.Lines.Filter.SetFilter("Component No.", 'WHEEL');
        Found := Card.Lines.First();
        Seen += Fact('after', Found, Card.Lines."Component No.".Value() + ':' + Card.Lines.Round.Value());
        Card.Close();
        Assert.AreEqual('before=T:SADDLE:2;after=T:WHEEL:5;', Seen, 'the row before the action and the other filtered row after it');
    end;

    [Test]
    procedure CardPartRefill_RoundsNoFilterAgain_FirstAfterAction()
    var
        Host: Record "LT PFU Host";
        Card: TestPage "LT PFU Round Card";
        Found: Boolean;
        Seen: Text;
    begin
        Initialize();
        Host.Get('KIT');
        Card.OpenEdit();
        Card.GoToRecord(Host);
        Card.Lines.Filter.SetFilter("Component No.", 'SADDLE');
        Found := Card.Lines.First();
        Seen := Fact('before', Found, Card.Lines."Component No.".Value() + ':' + Card.Lines.Round.Value());
        Card.UpdateLines.Invoke();
        Found := Card.Lines.First();
        Seen += Fact('after', Found, Card.Lines."Component No.".Value() + ':' + Card.Lines.Round.Value());
        Seen += 'filter=' + Card.Lines.Filter.GetFilter("Component No.") + ';';
        Card.Close();
        Assert.AreEqual('before=T:SADDLE:2;after=T:WHEEL:5;filter=;', Seen, 'First after the action without a new filter');
    end;

    [Test]
    procedure CardPartRefill_SelectedBeforeActionOpenEdit_FirstFindsRefilledRow()
    var
        Host: Record "LT PFU Host";
        Card: TestPage "LT PFU Select Card";
        Found: Boolean;
        Seen: Text;
    begin
        Initialize();
        Host.Get('KIT');
        Card.OpenEdit();
        Card.GoToRecord(Host);
        Card.Lines.Filter.SetFilter("Component No.", 'SADDLE');
        Found := Card.Lines.First();
        Seen := 'editable=' + Format(Card.Lines.Selected.Editable()) + ';';
        Card.Lines.Selected.SetValue(true);
        Seen += Fact('before', Found, Card.Lines."Component No.".Value() + ':' + Card.Lines.Round.Value() + ':' + Card.Lines.Selected.Value());
        Card.UpdateLines.Invoke();
        Card.Lines.Filter.SetFilter("Component No.", 'SADDLE');
        Found := Card.Lines.First();
        Seen += Fact('after', Found, Card.Lines."Component No.".Value() + ':' + Card.Lines.Round.Value() + ':' + Card.Lines.Selected.Value());
        Card.Close();
        Assert.AreEqual('editable=Yes;before=T:SADDLE:2:Yes;after=T:SADDLE:5:No;', Seen, 'the selected row before the action and the filtered row after it');
    end;

    [Test]
    procedure CardPartRefill_SelectedBeforeActionOpenView_SetValue()
    var
        Host: Record "LT PFU Host";
        Card: TestPage "LT PFU Select Card";
        Seen: Text;
    begin
        Initialize();
        Host.Get('KIT');
        Card.OpenView();
        Card.GoToRecord(Host);
        Card.Lines.Filter.SetFilter("Component No.", 'SADDLE');
        Card.Lines.First();
        Seen := 'editable=' + Format(Card.Lines.Selected.Editable()) + ';';
        Card.Lines.Selected.SetValue(true);
        Seen += 'set=' + Card.Lines.Selected.Value() + ';';
        Card.UpdateLines.Invoke();
        Card.Lines.Filter.SetFilter("Component No.", 'SADDLE');
        Seen += Fact('after', Card.Lines.First(), Card.Lines."Component No.".Value() + ':' + Card.Lines.Round.Value() + ':' + Card.Lines.Selected.Value());
        Card.Close();
        Assert.AreEqual('editable=No;set=Yes;after=T:SADDLE:5:No;', Seen, 'SetValue on the part of a host opened with OpenView');
    end;

    [Test]
    procedure CardPartRefill_HeldRowFirstInViewOpenEdit_FirstFindsFilteredRow()
    var
        Host: Record "LT PFU Host";
        Card: TestPage "LT PFU Card";
        Found: Boolean;
        Seen: Text;
    begin
        Initialize();
        Host.Get('KIT');
        Card.OpenEdit();
        Card.GoToRecord(Host);
        Card.Lines.Filter.SetFilter("Component No.", 'WHEEL');
        Found := Card.Lines.First();
        Seen := Fact('before', Found, Card.Lines."Component No.".Value());
        Card.UpdateLines.Invoke();
        Card.Lines.Filter.SetFilter("Component No.", 'WHEEL');
        Found := Card.Lines.First();
        Seen += Fact('after', Found, Card.Lines."Component No.".Value());
        Card.Close();
        Assert.AreEqual('before=T:WHEEL;after=T:WHEEL;', Seen, 'the filtered first row before and after the action');
    end;

    [Test]
    procedure CardPartRefill_SetValueBeforeActionOpenEdit_FirstFindsFilteredRow()
    var
        Host: Record "LT PFU Host";
        Card: TestPage "LT PFU Card";
        Found: Boolean;
        Seen: Text;
    begin
        Initialize();
        Host.Get('KIT');
        Card.OpenEdit();
        Card.GoToRecord(Host);
        Card.Lines.Filter.SetFilter("Component No.", 'SADDLE');
        Found := Card.Lines.First();
        Seen := 'editable=' + Format(Card.Lines."Component No.".Editable()) + ';';
        Card.Lines."Component No.".SetValue('SEAT');
        Seen += Fact('set', Found, Card.Lines."Component No.".Value());
        Card.UpdateLines.Invoke();
        Card.Lines.Filter.SetFilter("Component No.", 'SADDLE');
        Found := Card.Lines.First();
        Seen += Fact('after', Found, Card.Lines."Component No.".Value());
        Card.Close();
        Assert.AreEqual('editable=Yes;set=T:SEAT;after=T:SADDLE;', Seen, 'a write to the held row before the action');
    end;

    [Test]
    procedure CardPartRefill_SetValueBeforeActionOpenView_FirstFindsFilteredRow()
    var
        Host: Record "LT PFU Host";
        Card: TestPage "LT PFU Card";
        Found: Boolean;
        Seen: Text;
    begin
        Initialize();
        Host.Get('KIT');
        Card.OpenView();
        Card.GoToRecord(Host);
        Card.Lines.Filter.SetFilter("Component No.", 'SADDLE');
        Found := Card.Lines.First();
        Seen := 'editable=' + Format(Card.Lines."Component No.".Editable()) + ';';
        Card.Lines."Component No.".SetValue('SEAT');
        Seen += Fact('set', Found, Card.Lines."Component No.".Value());
        Card.UpdateLines.Invoke();
        Card.Lines.Filter.SetFilter("Component No.", 'SADDLE');
        Found := Card.Lines.First();
        Seen += Fact('after', Found, Card.Lines."Component No.".Value());
        Card.Close();
        Assert.AreEqual('editable=No;set=T:SEAT;after=T:SADDLE;', Seen, 'a write to the held row of a host opened with OpenView');
    end;

    [Test]
    procedure CardPartRefill_OtherFilterAfterActionOpenEdit_FirstFindsFilteredRow()
    var
        Host: Record "LT PFU Host";
        Card: TestPage "LT PFU Card";
        Found: Boolean;
        Seen: Text;
    begin
        Initialize();
        Host.Get('KIT');
        Card.OpenEdit();
        Card.GoToRecord(Host);
        Card.Lines.Filter.SetFilter("Component No.", 'SADDLE');
        Found := Card.Lines.First();
        Seen := Fact('before', Found, Card.Lines."Component No.".Value());
        Card.UpdateLines.Invoke();
        Card.Lines.Filter.SetFilter("Component No.", 'WHEEL');
        Found := Card.Lines.First();
        Seen += Fact('after', Found, Card.Lines."Component No.".Value());
        Card.Close();
        Assert.AreEqual('before=T:SADDLE;after=T:WHEEL;', Seen, 'the row before the action and the other filtered row after it');
    end;

    [Test]
    procedure CardPartRefill_NoFilterAgainOpenEdit_FirstAfterAction()
    var
        Host: Record "LT PFU Host";
        Card: TestPage "LT PFU Card";
        Found: Boolean;
        Seen: Text;
    begin
        Initialize();
        Host.Get('KIT');
        Card.OpenEdit();
        Card.GoToRecord(Host);
        Card.Lines.Filter.SetFilter("Component No.", 'SADDLE');
        Found := Card.Lines.First();
        Seen := Fact('before', Found, Card.Lines."Component No.".Value());
        Card.UpdateLines.Invoke();
        Found := Card.Lines.First();
        Seen += Fact('after', Found, Card.Lines."Component No.".Value());
        Seen += 'filter=' + Card.Lines.Filter.GetFilter("Component No.") + ';';
        Card.Close();
        Assert.AreEqual('before=T:SADDLE;after=T:WHEEL;filter=;', Seen, 'First after the action without a new filter');
    end;

    // A host step other than the action between the two filters. The host has a second row, NUT. On the Select Card the test
    //   sets Selected on the held row before the step, as the action cells do.

    local procedure InitializeTwoHosts()
    var
        Host: Record "LT PFU Host";
    begin
        Initialize();
        Host."No." := 'NUT';
        Host.Insert();
    end;

    local procedure CardShown(var Card: TestPage "LT PFU Card"): Text
    begin
        exit(Card.Lines."Component No.".Value());
    end;

    local procedure RoundShown(var Card: TestPage "LT PFU Round Card"): Text
    begin
        exit(Card.Lines."Component No.".Value() + ':' + Card.Lines.Round.Value());
    end;

    local procedure SelectShown(var Card: TestPage "LT PFU Select Card"): Text
    begin
        exit(Card.Lines."Component No.".Value() + ':' + Card.Lines.Round.Value() + ':' + Card.Lines.Selected.Value());
    end;

    [Test]
    procedure OpenEdit_Card_HostGoToKeyOtherRowBetweenFilters()
    var
        Host: Record "LT PFU Host";
        Card: TestPage "LT PFU Card";
        Found: Boolean;
        Moved: Boolean;
    begin
        InitializeTwoHosts();
        Host.Get('KIT');
        Card.OpenEdit();
        Card.GoToRecord(Host);
        Card.Lines.Filter.SetFilter("Component No.", 'SADDLE');
        Found := Card.Lines.First();
        Assert.AreEqual('before=T:SADDLE;', Fact('before', Found, CardShown(Card)), 'the filtered row before the host step');
        Moved := Card.GoToKey('NUT');
        Assert.IsTrue(Moved, 'what the host step returns');
        Assert.AreEqual('NUT', Card."No.".Value(), 'the host''s row after the step');
        Card.Lines.Filter.SetFilter("Component No.", 'SADDLE');
        Found := Card.Lines.First();
        Assert.AreEqual('after=T:SADDLE;', Fact('after', Found, CardShown(Card)), 'the filtered row after the host step');
        Card.Close();
    end;

    [Test]
    procedure OpenEdit_Card_HostGoToKeySameRowBetweenFilters()
    var
        Host: Record "LT PFU Host";
        Card: TestPage "LT PFU Card";
        Found: Boolean;
        Moved: Boolean;
    begin
        InitializeTwoHosts();
        Host.Get('KIT');
        Card.OpenEdit();
        Card.GoToRecord(Host);
        Card.Lines.Filter.SetFilter("Component No.", 'SADDLE');
        Found := Card.Lines.First();
        Assert.AreEqual('before=T:SADDLE;', Fact('before', Found, CardShown(Card)), 'the filtered row before the host step');
        Moved := Card.GoToKey('KIT');
        Assert.IsTrue(Moved, 'what the host step returns');
        Assert.AreEqual('KIT', Card."No.".Value(), 'the host''s row after the step');
        Card.Lines.Filter.SetFilter("Component No.", 'SADDLE');
        Found := Card.Lines.First();
        Assert.AreEqual('after=T:SADDLE;', Fact('after', Found, CardShown(Card)), 'the filtered row after the host step');
        Card.Close();
    end;

    [Test]
    procedure OpenEdit_Card_HostNextBetweenFilters()
    var
        Host: Record "LT PFU Host";
        Card: TestPage "LT PFU Card";
        Found: Boolean;
        Moved: Boolean;
    begin
        InitializeTwoHosts();
        Host.Get('KIT');
        Card.OpenEdit();
        Card.GoToRecord(Host);
        Card.Lines.Filter.SetFilter("Component No.", 'SADDLE');
        Found := Card.Lines.First();
        Assert.AreEqual('before=T:SADDLE;', Fact('before', Found, CardShown(Card)), 'the filtered row before the host step');
        Moved := Card.Next();
        Assert.IsTrue(Moved, 'what the host step returns');
        Assert.AreEqual('NUT', Card."No.".Value(), 'the host''s row after the step');
        Card.Lines.Filter.SetFilter("Component No.", 'SADDLE');
        Found := Card.Lines.First();
        Assert.AreEqual('after=T:SADDLE;', Fact('after', Found, CardShown(Card)), 'the filtered row after the host step');
        Card.Close();
    end;

    [Test]
    procedure OpenEdit_Card_HostPreviousBetweenFilters()
    var
        Host: Record "LT PFU Host";
        Card: TestPage "LT PFU Card";
        Found: Boolean;
        Moved: Boolean;
    begin
        InitializeTwoHosts();
        Host.Get('NUT');
        Card.OpenEdit();
        Card.GoToRecord(Host);
        Card.Lines.Filter.SetFilter("Component No.", 'SADDLE');
        Found := Card.Lines.First();
        Assert.AreEqual('before=T:SADDLE;', Fact('before', Found, CardShown(Card)), 'the filtered row before the host step');
        Moved := Card.Previous();
        Assert.IsTrue(Moved, 'what the host step returns');
        Assert.AreEqual('KIT', Card."No.".Value(), 'the host''s row after the step');
        Card.Lines.Filter.SetFilter("Component No.", 'SADDLE');
        Found := Card.Lines.First();
        Assert.AreEqual('after=T:SADDLE;', Fact('after', Found, CardShown(Card)), 'the filtered row after the host step');
        Card.Close();
    end;

    [Test]
    procedure OpenEdit_Card_HostFilterOtherRowBetweenFilters()
    var
        Host: Record "LT PFU Host";
        Card: TestPage "LT PFU Card";
        Found: Boolean;
    begin
        InitializeTwoHosts();
        Host.Get('KIT');
        Card.OpenEdit();
        Card.GoToRecord(Host);
        Card.Lines.Filter.SetFilter("Component No.", 'SADDLE');
        Found := Card.Lines.First();
        Assert.AreEqual('before=T:SADDLE;', Fact('before', Found, CardShown(Card)), 'the filtered row before the host step');
        Card.Filter.SetFilter("No.", 'NUT');
        Assert.AreEqual('NUT', Card."No.".Value(), 'the host''s row after the step');
        Card.Lines.Filter.SetFilter("Component No.", 'SADDLE');
        Found := Card.Lines.First();
        Assert.AreEqual('after=T:SADDLE;', Fact('after', Found, CardShown(Card)), 'the filtered row after the host step');
        Card.Close();
    end;

    [Test]
    procedure OpenEdit_Card_HostFilterSameRowBetweenFilters()
    var
        Host: Record "LT PFU Host";
        Card: TestPage "LT PFU Card";
        Found: Boolean;
    begin
        InitializeTwoHosts();
        Host.Get('KIT');
        Card.OpenEdit();
        Card.GoToRecord(Host);
        Card.Lines.Filter.SetFilter("Component No.", 'SADDLE');
        Found := Card.Lines.First();
        Assert.AreEqual('before=T:SADDLE;', Fact('before', Found, CardShown(Card)), 'the filtered row before the host step');
        Card.Filter.SetFilter("No.", 'KIT');
        Assert.AreEqual('KIT', Card."No.".Value(), 'the host''s row after the step');
        Card.Lines.Filter.SetFilter("Component No.", 'SADDLE');
        Found := Card.Lines.First();
        Assert.AreEqual('after=T:SADDLE;', Fact('after', Found, CardShown(Card)), 'the filtered row after the host step');
        Card.Close();
    end;

    [Test]
    procedure OpenEdit_Card_HostSetValueNoBetweenFilters()
    var
        Host: Record "LT PFU Host";
        Card: TestPage "LT PFU Card";
        Found: Boolean;
    begin
        InitializeTwoHosts();
        Host.Get('KIT');
        Card.OpenEdit();
        Card.GoToRecord(Host);
        Card.Lines.Filter.SetFilter("Component No.", 'SADDLE');
        Found := Card.Lines.First();
        Assert.AreEqual('before=T:SADDLE;', Fact('before', Found, CardShown(Card)), 'the filtered row before the host step');
        Card."No.".SetValue('KIT2');
        Assert.AreEqual('KIT', Card."No.".Value(), 'the host''s row after the step');
        Card.Lines.Filter.SetFilter("Component No.", 'SADDLE');
        Found := Card.Lines.First();
        Assert.AreEqual('after=T:SADDLE;', Fact('after', Found, CardShown(Card)), 'the filtered row after the host step');
        Card.Close();
    end;

    [Test]
    procedure OpenView_Card_HostGoToKeyOtherRowBetweenFilters()
    var
        Host: Record "LT PFU Host";
        Card: TestPage "LT PFU Card";
        Found: Boolean;
        Moved: Boolean;
    begin
        InitializeTwoHosts();
        Host.Get('KIT');
        Card.OpenView();
        Card.GoToRecord(Host);
        Card.Lines.Filter.SetFilter("Component No.", 'SADDLE');
        Found := Card.Lines.First();
        Assert.AreEqual('before=T:SADDLE;', Fact('before', Found, CardShown(Card)), 'the filtered row before the host step');
        Moved := Card.GoToKey('NUT');
        Assert.IsTrue(Moved, 'what the host step returns');
        Assert.AreEqual('NUT', Card."No.".Value(), 'the host''s row after the step');
        Card.Lines.Filter.SetFilter("Component No.", 'SADDLE');
        Found := Card.Lines.First();
        Assert.AreEqual('after=T:SADDLE;', Fact('after', Found, CardShown(Card)), 'the filtered row after the host step');
        Card.Close();
    end;

    [Test]
    procedure OpenView_Card_HostGoToKeySameRowBetweenFilters()
    var
        Host: Record "LT PFU Host";
        Card: TestPage "LT PFU Card";
        Found: Boolean;
        Moved: Boolean;
    begin
        InitializeTwoHosts();
        Host.Get('KIT');
        Card.OpenView();
        Card.GoToRecord(Host);
        Card.Lines.Filter.SetFilter("Component No.", 'SADDLE');
        Found := Card.Lines.First();
        Assert.AreEqual('before=T:SADDLE;', Fact('before', Found, CardShown(Card)), 'the filtered row before the host step');
        Moved := Card.GoToKey('KIT');
        Assert.IsTrue(Moved, 'what the host step returns');
        Assert.AreEqual('KIT', Card."No.".Value(), 'the host''s row after the step');
        Card.Lines.Filter.SetFilter("Component No.", 'SADDLE');
        Found := Card.Lines.First();
        Assert.AreEqual('after=T:SADDLE;', Fact('after', Found, CardShown(Card)), 'the filtered row after the host step');
        Card.Close();
    end;

    [Test]
    procedure OpenView_Card_HostNextBetweenFilters()
    var
        Host: Record "LT PFU Host";
        Card: TestPage "LT PFU Card";
        Found: Boolean;
        Moved: Boolean;
    begin
        InitializeTwoHosts();
        Host.Get('KIT');
        Card.OpenView();
        Card.GoToRecord(Host);
        Card.Lines.Filter.SetFilter("Component No.", 'SADDLE');
        Found := Card.Lines.First();
        Assert.AreEqual('before=T:SADDLE;', Fact('before', Found, CardShown(Card)), 'the filtered row before the host step');
        Moved := Card.Next();
        Assert.IsTrue(Moved, 'what the host step returns');
        Assert.AreEqual('NUT', Card."No.".Value(), 'the host''s row after the step');
        Card.Lines.Filter.SetFilter("Component No.", 'SADDLE');
        Found := Card.Lines.First();
        Assert.AreEqual('after=T:SADDLE;', Fact('after', Found, CardShown(Card)), 'the filtered row after the host step');
        Card.Close();
    end;

    [Test]
    procedure OpenView_Card_HostPreviousBetweenFilters()
    var
        Host: Record "LT PFU Host";
        Card: TestPage "LT PFU Card";
        Found: Boolean;
        Moved: Boolean;
    begin
        InitializeTwoHosts();
        Host.Get('NUT');
        Card.OpenView();
        Card.GoToRecord(Host);
        Card.Lines.Filter.SetFilter("Component No.", 'SADDLE');
        Found := Card.Lines.First();
        Assert.AreEqual('before=T:SADDLE;', Fact('before', Found, CardShown(Card)), 'the filtered row before the host step');
        Moved := Card.Previous();
        Assert.IsTrue(Moved, 'what the host step returns');
        Assert.AreEqual('KIT', Card."No.".Value(), 'the host''s row after the step');
        Card.Lines.Filter.SetFilter("Component No.", 'SADDLE');
        Found := Card.Lines.First();
        Assert.AreEqual('after=T:SADDLE;', Fact('after', Found, CardShown(Card)), 'the filtered row after the host step');
        Card.Close();
    end;

    [Test]
    procedure OpenView_Card_HostFilterOtherRowBetweenFilters()
    var
        Host: Record "LT PFU Host";
        Card: TestPage "LT PFU Card";
        Found: Boolean;
    begin
        InitializeTwoHosts();
        Host.Get('KIT');
        Card.OpenView();
        Card.GoToRecord(Host);
        Card.Lines.Filter.SetFilter("Component No.", 'SADDLE');
        Found := Card.Lines.First();
        Assert.AreEqual('before=T:SADDLE;', Fact('before', Found, CardShown(Card)), 'the filtered row before the host step');
        Card.Filter.SetFilter("No.", 'NUT');
        Assert.AreEqual('NUT', Card."No.".Value(), 'the host''s row after the step');
        Card.Lines.Filter.SetFilter("Component No.", 'SADDLE');
        Found := Card.Lines.First();
        Assert.AreEqual('after=T:SADDLE;', Fact('after', Found, CardShown(Card)), 'the filtered row after the host step');
        Card.Close();
    end;

    [Test]
    procedure OpenView_Card_HostFilterSameRowBetweenFilters()
    var
        Host: Record "LT PFU Host";
        Card: TestPage "LT PFU Card";
        Found: Boolean;
    begin
        InitializeTwoHosts();
        Host.Get('KIT');
        Card.OpenView();
        Card.GoToRecord(Host);
        Card.Lines.Filter.SetFilter("Component No.", 'SADDLE');
        Found := Card.Lines.First();
        Assert.AreEqual('before=T:SADDLE;', Fact('before', Found, CardShown(Card)), 'the filtered row before the host step');
        Card.Filter.SetFilter("No.", 'KIT');
        Assert.AreEqual('KIT', Card."No.".Value(), 'the host''s row after the step');
        Card.Lines.Filter.SetFilter("Component No.", 'SADDLE');
        Found := Card.Lines.First();
        Assert.AreEqual('after=T:SADDLE;', Fact('after', Found, CardShown(Card)), 'the filtered row after the host step');
        Card.Close();
    end;

    [Test]
    procedure OpenView_Card_HostSetValueNoBetweenFilters()
    var
        Host: Record "LT PFU Host";
        Card: TestPage "LT PFU Card";
        Found: Boolean;
    begin
        InitializeTwoHosts();
        Host.Get('KIT');
        Card.OpenView();
        Card.GoToRecord(Host);
        Card.Lines.Filter.SetFilter("Component No.", 'SADDLE');
        Found := Card.Lines.First();
        Assert.AreEqual('before=T:SADDLE;', Fact('before', Found, CardShown(Card)), 'the filtered row before the host step');
        Card."No.".SetValue('KIT2');
        Assert.AreEqual('KIT', Card."No.".Value(), 'the host''s row after the step');
        Card.Lines.Filter.SetFilter("Component No.", 'SADDLE');
        Found := Card.Lines.First();
        Assert.AreEqual('after=T:SADDLE;', Fact('after', Found, CardShown(Card)), 'the filtered row after the host step');
        Card.Close();
    end;

    [Test]
    procedure OpenEdit_RoundCard_HostGoToKeyOtherRowBetweenFilters()
    var
        Host: Record "LT PFU Host";
        Card: TestPage "LT PFU Round Card";
        Found: Boolean;
        Moved: Boolean;
    begin
        InitializeTwoHosts();
        Host.Get('KIT');
        Card.OpenEdit();
        Card.GoToRecord(Host);
        Card.Lines.Filter.SetFilter("Component No.", 'SADDLE');
        Found := Card.Lines.First();
        Assert.AreEqual('before=T:SADDLE:2;', Fact('before', Found, RoundShown(Card)), 'the filtered row before the host step');
        Moved := Card.GoToKey('NUT');
        Assert.IsTrue(Moved, 'what the host step returns');
        Assert.AreEqual('NUT', Card."No.".Value(), 'the host''s row after the step');
        Card.Lines.Filter.SetFilter("Component No.", 'SADDLE');
        Found := Card.Lines.First();
        Assert.AreEqual('after=T:SADDLE:4;', Fact('after', Found, RoundShown(Card)), 'the filtered row after the host step');
        Card.Close();
    end;

    [Test]
    procedure OpenEdit_RoundCard_HostGoToKeySameRowBetweenFilters()
    var
        Host: Record "LT PFU Host";
        Card: TestPage "LT PFU Round Card";
        Found: Boolean;
        Moved: Boolean;
    begin
        InitializeTwoHosts();
        Host.Get('KIT');
        Card.OpenEdit();
        Card.GoToRecord(Host);
        Card.Lines.Filter.SetFilter("Component No.", 'SADDLE');
        Found := Card.Lines.First();
        Assert.AreEqual('before=T:SADDLE:2;', Fact('before', Found, RoundShown(Card)), 'the filtered row before the host step');
        Moved := Card.GoToKey('KIT');
        Assert.IsTrue(Moved, 'what the host step returns');
        Assert.AreEqual('KIT', Card."No.".Value(), 'the host''s row after the step');
        Card.Lines.Filter.SetFilter("Component No.", 'SADDLE');
        Found := Card.Lines.First();
        Assert.AreEqual('after=T:SADDLE:3;', Fact('after', Found, RoundShown(Card)), 'the filtered row after the host step');
        Card.Close();
    end;

    [Test]
    procedure OpenEdit_RoundCard_HostNextBetweenFilters()
    var
        Host: Record "LT PFU Host";
        Card: TestPage "LT PFU Round Card";
        Found: Boolean;
        Moved: Boolean;
    begin
        InitializeTwoHosts();
        Host.Get('KIT');
        Card.OpenEdit();
        Card.GoToRecord(Host);
        Card.Lines.Filter.SetFilter("Component No.", 'SADDLE');
        Found := Card.Lines.First();
        Assert.AreEqual('before=T:SADDLE:2;', Fact('before', Found, RoundShown(Card)), 'the filtered row before the host step');
        Moved := Card.Next();
        Assert.IsTrue(Moved, 'what the host step returns');
        Assert.AreEqual('NUT', Card."No.".Value(), 'the host''s row after the step');
        Card.Lines.Filter.SetFilter("Component No.", 'SADDLE');
        Found := Card.Lines.First();
        Assert.AreEqual('after=T:SADDLE:3;', Fact('after', Found, RoundShown(Card)), 'the filtered row after the host step');
        Card.Close();
    end;

    [Test]
    procedure OpenEdit_RoundCard_HostPreviousBetweenFilters()
    var
        Host: Record "LT PFU Host";
        Card: TestPage "LT PFU Round Card";
        Found: Boolean;
        Moved: Boolean;
    begin
        InitializeTwoHosts();
        Host.Get('NUT');
        Card.OpenEdit();
        Card.GoToRecord(Host);
        Card.Lines.Filter.SetFilter("Component No.", 'SADDLE');
        Found := Card.Lines.First();
        Assert.AreEqual('before=T:SADDLE:3;', Fact('before', Found, RoundShown(Card)), 'the filtered row before the host step');
        Moved := Card.Previous();
        Assert.IsTrue(Moved, 'what the host step returns');
        Assert.AreEqual('KIT', Card."No.".Value(), 'the host''s row after the step');
        Card.Lines.Filter.SetFilter("Component No.", 'SADDLE');
        Found := Card.Lines.First();
        Assert.AreEqual('after=T:SADDLE:4;', Fact('after', Found, RoundShown(Card)), 'the filtered row after the host step');
        Card.Close();
    end;

    [Test]
    procedure OpenEdit_RoundCard_HostFilterOtherRowBetweenFilters()
    var
        Host: Record "LT PFU Host";
        Card: TestPage "LT PFU Round Card";
        Found: Boolean;
    begin
        InitializeTwoHosts();
        Host.Get('KIT');
        Card.OpenEdit();
        Card.GoToRecord(Host);
        Card.Lines.Filter.SetFilter("Component No.", 'SADDLE');
        Found := Card.Lines.First();
        Assert.AreEqual('before=T:SADDLE:2;', Fact('before', Found, RoundShown(Card)), 'the filtered row before the host step');
        Card.Filter.SetFilter("No.", 'NUT');
        Assert.AreEqual('NUT', Card."No.".Value(), 'the host''s row after the step');
        Card.Lines.Filter.SetFilter("Component No.", 'SADDLE');
        Found := Card.Lines.First();
        Assert.AreEqual('after=T:SADDLE:3;', Fact('after', Found, RoundShown(Card)), 'the filtered row after the host step');
        Card.Close();
    end;

    [Test]
    procedure OpenEdit_RoundCard_HostFilterSameRowBetweenFilters()
    var
        Host: Record "LT PFU Host";
        Card: TestPage "LT PFU Round Card";
        Found: Boolean;
    begin
        InitializeTwoHosts();
        Host.Get('KIT');
        Card.OpenEdit();
        Card.GoToRecord(Host);
        Card.Lines.Filter.SetFilter("Component No.", 'SADDLE');
        Found := Card.Lines.First();
        Assert.AreEqual('before=T:SADDLE:2;', Fact('before', Found, RoundShown(Card)), 'the filtered row before the host step');
        Card.Filter.SetFilter("No.", 'KIT');
        Assert.AreEqual('KIT', Card."No.".Value(), 'the host''s row after the step');
        Card.Lines.Filter.SetFilter("Component No.", 'SADDLE');
        Found := Card.Lines.First();
        Assert.AreEqual('after=T:SADDLE:3;', Fact('after', Found, RoundShown(Card)), 'the filtered row after the host step');
        Card.Close();
    end;

    [Test]
    procedure OpenEdit_RoundCard_HostSetValueNoBetweenFilters()
    var
        Host: Record "LT PFU Host";
        Card: TestPage "LT PFU Round Card";
        Found: Boolean;
    begin
        InitializeTwoHosts();
        Host.Get('KIT');
        Card.OpenEdit();
        Card.GoToRecord(Host);
        Card.Lines.Filter.SetFilter("Component No.", 'SADDLE');
        Found := Card.Lines.First();
        Assert.AreEqual('before=T:SADDLE:2;', Fact('before', Found, RoundShown(Card)), 'the filtered row before the host step');
        Card."No.".SetValue('KIT2');
        Assert.AreEqual('KIT', Card."No.".Value(), 'the host''s row after the step');
        Card.Lines.Filter.SetFilter("Component No.", 'SADDLE');
        Found := Card.Lines.First();
        Assert.AreEqual('after=T:SADDLE:2;', Fact('after', Found, RoundShown(Card)), 'the filtered row after the host step');
        Card.Close();
    end;

    [Test]
    procedure OpenView_RoundCard_HostGoToKeyOtherRowBetweenFilters()
    var
        Host: Record "LT PFU Host";
        Card: TestPage "LT PFU Round Card";
        Found: Boolean;
        Moved: Boolean;
    begin
        InitializeTwoHosts();
        Host.Get('KIT');
        Card.OpenView();
        Card.GoToRecord(Host);
        Card.Lines.Filter.SetFilter("Component No.", 'SADDLE');
        Found := Card.Lines.First();
        Assert.AreEqual('before=T:SADDLE:2;', Fact('before', Found, RoundShown(Card)), 'the filtered row before the host step');
        Moved := Card.GoToKey('NUT');
        Assert.IsTrue(Moved, 'what the host step returns');
        Assert.AreEqual('NUT', Card."No.".Value(), 'the host''s row after the step');
        Card.Lines.Filter.SetFilter("Component No.", 'SADDLE');
        Found := Card.Lines.First();
        Assert.AreEqual('after=T:SADDLE:4;', Fact('after', Found, RoundShown(Card)), 'the filtered row after the host step');
        Card.Close();
    end;

    [Test]
    procedure OpenView_RoundCard_HostGoToKeySameRowBetweenFilters()
    var
        Host: Record "LT PFU Host";
        Card: TestPage "LT PFU Round Card";
        Found: Boolean;
        Moved: Boolean;
    begin
        InitializeTwoHosts();
        Host.Get('KIT');
        Card.OpenView();
        Card.GoToRecord(Host);
        Card.Lines.Filter.SetFilter("Component No.", 'SADDLE');
        Found := Card.Lines.First();
        Assert.AreEqual('before=T:SADDLE:2;', Fact('before', Found, RoundShown(Card)), 'the filtered row before the host step');
        Moved := Card.GoToKey('KIT');
        Assert.IsTrue(Moved, 'what the host step returns');
        Assert.AreEqual('KIT', Card."No.".Value(), 'the host''s row after the step');
        Card.Lines.Filter.SetFilter("Component No.", 'SADDLE');
        Found := Card.Lines.First();
        Assert.AreEqual('after=T:SADDLE:3;', Fact('after', Found, RoundShown(Card)), 'the filtered row after the host step');
        Card.Close();
    end;

    [Test]
    procedure OpenView_RoundCard_HostNextBetweenFilters()
    var
        Host: Record "LT PFU Host";
        Card: TestPage "LT PFU Round Card";
        Found: Boolean;
        Moved: Boolean;
    begin
        InitializeTwoHosts();
        Host.Get('KIT');
        Card.OpenView();
        Card.GoToRecord(Host);
        Card.Lines.Filter.SetFilter("Component No.", 'SADDLE');
        Found := Card.Lines.First();
        Assert.AreEqual('before=T:SADDLE:2;', Fact('before', Found, RoundShown(Card)), 'the filtered row before the host step');
        Moved := Card.Next();
        Assert.IsTrue(Moved, 'what the host step returns');
        Assert.AreEqual('NUT', Card."No.".Value(), 'the host''s row after the step');
        Card.Lines.Filter.SetFilter("Component No.", 'SADDLE');
        Found := Card.Lines.First();
        Assert.AreEqual('after=T:SADDLE:3;', Fact('after', Found, RoundShown(Card)), 'the filtered row after the host step');
        Card.Close();
    end;

    [Test]
    procedure OpenView_RoundCard_HostPreviousBetweenFilters()
    var
        Host: Record "LT PFU Host";
        Card: TestPage "LT PFU Round Card";
        Found: Boolean;
        Moved: Boolean;
    begin
        InitializeTwoHosts();
        Host.Get('NUT');
        Card.OpenView();
        Card.GoToRecord(Host);
        Card.Lines.Filter.SetFilter("Component No.", 'SADDLE');
        Found := Card.Lines.First();
        Assert.AreEqual('before=T:SADDLE:3;', Fact('before', Found, RoundShown(Card)), 'the filtered row before the host step');
        Moved := Card.Previous();
        Assert.IsTrue(Moved, 'what the host step returns');
        Assert.AreEqual('KIT', Card."No.".Value(), 'the host''s row after the step');
        Card.Lines.Filter.SetFilter("Component No.", 'SADDLE');
        Found := Card.Lines.First();
        Assert.AreEqual('after=T:SADDLE:4;', Fact('after', Found, RoundShown(Card)), 'the filtered row after the host step');
        Card.Close();
    end;

    [Test]
    procedure OpenView_RoundCard_HostFilterOtherRowBetweenFilters()
    var
        Host: Record "LT PFU Host";
        Card: TestPage "LT PFU Round Card";
        Found: Boolean;
    begin
        InitializeTwoHosts();
        Host.Get('KIT');
        Card.OpenView();
        Card.GoToRecord(Host);
        Card.Lines.Filter.SetFilter("Component No.", 'SADDLE');
        Found := Card.Lines.First();
        Assert.AreEqual('before=T:SADDLE:2;', Fact('before', Found, RoundShown(Card)), 'the filtered row before the host step');
        Card.Filter.SetFilter("No.", 'NUT');
        Assert.AreEqual('NUT', Card."No.".Value(), 'the host''s row after the step');
        Card.Lines.Filter.SetFilter("Component No.", 'SADDLE');
        Found := Card.Lines.First();
        Assert.AreEqual('after=T:SADDLE:3;', Fact('after', Found, RoundShown(Card)), 'the filtered row after the host step');
        Card.Close();
    end;

    [Test]
    procedure OpenView_RoundCard_HostFilterSameRowBetweenFilters()
    var
        Host: Record "LT PFU Host";
        Card: TestPage "LT PFU Round Card";
        Found: Boolean;
    begin
        InitializeTwoHosts();
        Host.Get('KIT');
        Card.OpenView();
        Card.GoToRecord(Host);
        Card.Lines.Filter.SetFilter("Component No.", 'SADDLE');
        Found := Card.Lines.First();
        Assert.AreEqual('before=T:SADDLE:2;', Fact('before', Found, RoundShown(Card)), 'the filtered row before the host step');
        Card.Filter.SetFilter("No.", 'KIT');
        Assert.AreEqual('KIT', Card."No.".Value(), 'the host''s row after the step');
        Card.Lines.Filter.SetFilter("Component No.", 'SADDLE');
        Found := Card.Lines.First();
        Assert.AreEqual('after=T:SADDLE:3;', Fact('after', Found, RoundShown(Card)), 'the filtered row after the host step');
        Card.Close();
    end;

    [Test]
    procedure OpenView_RoundCard_HostSetValueNoBetweenFilters()
    var
        Host: Record "LT PFU Host";
        Card: TestPage "LT PFU Round Card";
        Found: Boolean;
    begin
        InitializeTwoHosts();
        Host.Get('KIT');
        Card.OpenView();
        Card.GoToRecord(Host);
        Card.Lines.Filter.SetFilter("Component No.", 'SADDLE');
        Found := Card.Lines.First();
        Assert.AreEqual('before=T:SADDLE:2;', Fact('before', Found, RoundShown(Card)), 'the filtered row before the host step');
        Card."No.".SetValue('KIT2');
        Assert.AreEqual('KIT', Card."No.".Value(), 'the host''s row after the step');
        Card.Lines.Filter.SetFilter("Component No.", 'SADDLE');
        Found := Card.Lines.First();
        Assert.AreEqual('after=T:SADDLE:2;', Fact('after', Found, RoundShown(Card)), 'the filtered row after the host step');
        Card.Close();
    end;

    [Test]
    procedure OpenEdit_SelectCard_HostGoToKeyOtherRowBetweenFilters()
    var
        Host: Record "LT PFU Host";
        Card: TestPage "LT PFU Select Card";
        Found: Boolean;
        Moved: Boolean;
    begin
        InitializeTwoHosts();
        Host.Get('KIT');
        Card.OpenEdit();
        Card.GoToRecord(Host);
        Card.Lines.Filter.SetFilter("Component No.", 'SADDLE');
        Found := Card.Lines.First();
        Card.Lines.Selected.SetValue(true);
        Assert.AreEqual('before=T:SADDLE:2:Yes;', Fact('before', Found, SelectShown(Card)), 'the filtered row before the host step');
        Moved := Card.GoToKey('NUT');
        Assert.IsTrue(Moved, 'what the host step returns');
        Assert.AreEqual('NUT', Card."No.".Value(), 'the host''s row after the step');
        Card.Lines.Filter.SetFilter("Component No.", 'SADDLE');
        Found := Card.Lines.First();
        Assert.AreEqual('after=T:SADDLE:4:No;', Fact('after', Found, SelectShown(Card)), 'the filtered row after the host step');
        Card.Close();
    end;

    [Test]
    procedure OpenEdit_SelectCard_HostGoToKeySameRowBetweenFilters()
    var
        Host: Record "LT PFU Host";
        Card: TestPage "LT PFU Select Card";
        Found: Boolean;
        Moved: Boolean;
    begin
        InitializeTwoHosts();
        Host.Get('KIT');
        Card.OpenEdit();
        Card.GoToRecord(Host);
        Card.Lines.Filter.SetFilter("Component No.", 'SADDLE');
        Found := Card.Lines.First();
        Card.Lines.Selected.SetValue(true);
        Assert.AreEqual('before=T:SADDLE:2:Yes;', Fact('before', Found, SelectShown(Card)), 'the filtered row before the host step');
        Moved := Card.GoToKey('KIT');
        Assert.IsTrue(Moved, 'what the host step returns');
        Assert.AreEqual('KIT', Card."No.".Value(), 'the host''s row after the step');
        Card.Lines.Filter.SetFilter("Component No.", 'SADDLE');
        Found := Card.Lines.First();
        Assert.AreEqual('after=T:SADDLE:3:No;', Fact('after', Found, SelectShown(Card)), 'the filtered row after the host step');
        Card.Close();
    end;

    [Test]
    procedure OpenEdit_SelectCard_HostNextBetweenFilters()
    var
        Host: Record "LT PFU Host";
        Card: TestPage "LT PFU Select Card";
        Found: Boolean;
        Moved: Boolean;
    begin
        InitializeTwoHosts();
        Host.Get('KIT');
        Card.OpenEdit();
        Card.GoToRecord(Host);
        Card.Lines.Filter.SetFilter("Component No.", 'SADDLE');
        Found := Card.Lines.First();
        Card.Lines.Selected.SetValue(true);
        Assert.AreEqual('before=T:SADDLE:2:Yes;', Fact('before', Found, SelectShown(Card)), 'the filtered row before the host step');
        Moved := Card.Next();
        Assert.IsTrue(Moved, 'what the host step returns');
        Assert.AreEqual('NUT', Card."No.".Value(), 'the host''s row after the step');
        Card.Lines.Filter.SetFilter("Component No.", 'SADDLE');
        Found := Card.Lines.First();
        Assert.AreEqual('after=T:SADDLE:3:No;', Fact('after', Found, SelectShown(Card)), 'the filtered row after the host step');
        Card.Close();
    end;

    [Test]
    procedure OpenEdit_SelectCard_HostPreviousBetweenFilters()
    var
        Host: Record "LT PFU Host";
        Card: TestPage "LT PFU Select Card";
        Found: Boolean;
        Moved: Boolean;
    begin
        InitializeTwoHosts();
        Host.Get('NUT');
        Card.OpenEdit();
        Card.GoToRecord(Host);
        Card.Lines.Filter.SetFilter("Component No.", 'SADDLE');
        Found := Card.Lines.First();
        Card.Lines.Selected.SetValue(true);
        Assert.AreEqual('before=T:SADDLE:3:Yes;', Fact('before', Found, SelectShown(Card)), 'the filtered row before the host step');
        Moved := Card.Previous();
        Assert.IsTrue(Moved, 'what the host step returns');
        Assert.AreEqual('KIT', Card."No.".Value(), 'the host''s row after the step');
        Card.Lines.Filter.SetFilter("Component No.", 'SADDLE');
        Found := Card.Lines.First();
        Assert.AreEqual('after=T:SADDLE:4:No;', Fact('after', Found, SelectShown(Card)), 'the filtered row after the host step');
        Card.Close();
    end;

    [Test]
    procedure OpenEdit_SelectCard_HostFilterOtherRowBetweenFilters()
    var
        Host: Record "LT PFU Host";
        Card: TestPage "LT PFU Select Card";
        Found: Boolean;
    begin
        InitializeTwoHosts();
        Host.Get('KIT');
        Card.OpenEdit();
        Card.GoToRecord(Host);
        Card.Lines.Filter.SetFilter("Component No.", 'SADDLE');
        Found := Card.Lines.First();
        Card.Lines.Selected.SetValue(true);
        Assert.AreEqual('before=T:SADDLE:2:Yes;', Fact('before', Found, SelectShown(Card)), 'the filtered row before the host step');
        Card.Filter.SetFilter("No.", 'NUT');
        Assert.AreEqual('NUT', Card."No.".Value(), 'the host''s row after the step');
        Card.Lines.Filter.SetFilter("Component No.", 'SADDLE');
        Found := Card.Lines.First();
        Assert.AreEqual('after=T:SADDLE:3:No;', Fact('after', Found, SelectShown(Card)), 'the filtered row after the host step');
        Card.Close();
    end;

    [Test]
    procedure OpenEdit_SelectCard_HostFilterSameRowBetweenFilters()
    var
        Host: Record "LT PFU Host";
        Card: TestPage "LT PFU Select Card";
        Found: Boolean;
    begin
        InitializeTwoHosts();
        Host.Get('KIT');
        Card.OpenEdit();
        Card.GoToRecord(Host);
        Card.Lines.Filter.SetFilter("Component No.", 'SADDLE');
        Found := Card.Lines.First();
        Card.Lines.Selected.SetValue(true);
        Assert.AreEqual('before=T:SADDLE:2:Yes;', Fact('before', Found, SelectShown(Card)), 'the filtered row before the host step');
        Card.Filter.SetFilter("No.", 'KIT');
        Assert.AreEqual('KIT', Card."No.".Value(), 'the host''s row after the step');
        Card.Lines.Filter.SetFilter("Component No.", 'SADDLE');
        Found := Card.Lines.First();
        Assert.AreEqual('after=T:SADDLE:3:No;', Fact('after', Found, SelectShown(Card)), 'the filtered row after the host step');
        Card.Close();
    end;

    [Test]
    procedure OpenEdit_SelectCard_HostSetValueNoBetweenFilters()
    var
        Host: Record "LT PFU Host";
        Card: TestPage "LT PFU Select Card";
        Found: Boolean;
    begin
        InitializeTwoHosts();
        Host.Get('KIT');
        Card.OpenEdit();
        Card.GoToRecord(Host);
        Card.Lines.Filter.SetFilter("Component No.", 'SADDLE');
        Found := Card.Lines.First();
        Card.Lines.Selected.SetValue(true);
        Assert.AreEqual('before=T:SADDLE:2:Yes;', Fact('before', Found, SelectShown(Card)), 'the filtered row before the host step');
        Card."No.".SetValue('KIT2');
        Assert.AreEqual('KIT', Card."No.".Value(), 'the host''s row after the step');
        Card.Lines.Filter.SetFilter("Component No.", 'SADDLE');
        Found := Card.Lines.First();
        Assert.AreEqual('after=T:SADDLE:2:Yes;', Fact('after', Found, SelectShown(Card)), 'the filtered row after the host step');
        Card.Close();
    end;

    [Test]
    procedure OpenEdit_SelectCard_HostGoToRecordSameRowBetweenFilters()
    var
        Host: Record "LT PFU Host";
        Card: TestPage "LT PFU Select Card";
        Found: Boolean;
        Moved: Boolean;
    begin
        InitializeTwoHosts();
        Host.Get('KIT');
        Card.OpenEdit();
        Card.GoToRecord(Host);
        Card.Lines.Filter.SetFilter("Component No.", 'SADDLE');
        Found := Card.Lines.First();
        Card.Lines.Selected.SetValue(true);
        Assert.AreEqual('before=T:SADDLE:2:Yes;', Fact('before', Found, SelectShown(Card)), 'the filtered row before the host step');
        Moved := Card.GoToRecord(Host);
        Assert.IsTrue(Moved, 'what the host step returns');
        Assert.AreEqual('KIT', Card."No.".Value(), 'the host''s row after the step');
        Card.Lines.Filter.SetFilter("Component No.", 'SADDLE');
        Found := Card.Lines.First();
        Assert.AreEqual('after=T:SADDLE:3:No;', Fact('after', Found, SelectShown(Card)), 'the filtered row after the host step');
        Card.Close();
    end;

    [Test]
    procedure OpenView_SelectCard_HostGoToKeyOtherRowBetweenFilters()
    var
        Host: Record "LT PFU Host";
        Card: TestPage "LT PFU Select Card";
        Found: Boolean;
        Moved: Boolean;
    begin
        InitializeTwoHosts();
        Host.Get('KIT');
        Card.OpenView();
        Card.GoToRecord(Host);
        Card.Lines.Filter.SetFilter("Component No.", 'SADDLE');
        Found := Card.Lines.First();
        Card.Lines.Selected.SetValue(true);
        Assert.AreEqual('before=T:SADDLE:2:Yes;', Fact('before', Found, SelectShown(Card)), 'the filtered row before the host step');
        Moved := Card.GoToKey('NUT');
        Assert.IsTrue(Moved, 'what the host step returns');
        Assert.AreEqual('NUT', Card."No.".Value(), 'the host''s row after the step');
        Card.Lines.Filter.SetFilter("Component No.", 'SADDLE');
        Found := Card.Lines.First();
        Assert.AreEqual('after=T:SADDLE:4:No;', Fact('after', Found, SelectShown(Card)), 'the filtered row after the host step');
        Card.Close();
    end;

    [Test]
    procedure OpenView_SelectCard_HostGoToKeySameRowBetweenFilters()
    var
        Host: Record "LT PFU Host";
        Card: TestPage "LT PFU Select Card";
        Found: Boolean;
        Moved: Boolean;
    begin
        InitializeTwoHosts();
        Host.Get('KIT');
        Card.OpenView();
        Card.GoToRecord(Host);
        Card.Lines.Filter.SetFilter("Component No.", 'SADDLE');
        Found := Card.Lines.First();
        Card.Lines.Selected.SetValue(true);
        Assert.AreEqual('before=T:SADDLE:2:Yes;', Fact('before', Found, SelectShown(Card)), 'the filtered row before the host step');
        Moved := Card.GoToKey('KIT');
        Assert.IsTrue(Moved, 'what the host step returns');
        Assert.AreEqual('KIT', Card."No.".Value(), 'the host''s row after the step');
        Card.Lines.Filter.SetFilter("Component No.", 'SADDLE');
        Found := Card.Lines.First();
        Assert.AreEqual('after=T:SADDLE:3:No;', Fact('after', Found, SelectShown(Card)), 'the filtered row after the host step');
        Card.Close();
    end;

    [Test]
    procedure OpenView_SelectCard_HostNextBetweenFilters()
    var
        Host: Record "LT PFU Host";
        Card: TestPage "LT PFU Select Card";
        Found: Boolean;
        Moved: Boolean;
    begin
        InitializeTwoHosts();
        Host.Get('KIT');
        Card.OpenView();
        Card.GoToRecord(Host);
        Card.Lines.Filter.SetFilter("Component No.", 'SADDLE');
        Found := Card.Lines.First();
        Card.Lines.Selected.SetValue(true);
        Assert.AreEqual('before=T:SADDLE:2:Yes;', Fact('before', Found, SelectShown(Card)), 'the filtered row before the host step');
        Moved := Card.Next();
        Assert.IsTrue(Moved, 'what the host step returns');
        Assert.AreEqual('NUT', Card."No.".Value(), 'the host''s row after the step');
        Card.Lines.Filter.SetFilter("Component No.", 'SADDLE');
        Found := Card.Lines.First();
        Assert.AreEqual('after=T:SADDLE:3:No;', Fact('after', Found, SelectShown(Card)), 'the filtered row after the host step');
        Card.Close();
    end;

    [Test]
    procedure OpenView_SelectCard_HostPreviousBetweenFilters()
    var
        Host: Record "LT PFU Host";
        Card: TestPage "LT PFU Select Card";
        Found: Boolean;
        Moved: Boolean;
    begin
        InitializeTwoHosts();
        Host.Get('NUT');
        Card.OpenView();
        Card.GoToRecord(Host);
        Card.Lines.Filter.SetFilter("Component No.", 'SADDLE');
        Found := Card.Lines.First();
        Card.Lines.Selected.SetValue(true);
        Assert.AreEqual('before=T:SADDLE:3:Yes;', Fact('before', Found, SelectShown(Card)), 'the filtered row before the host step');
        Moved := Card.Previous();
        Assert.IsTrue(Moved, 'what the host step returns');
        Assert.AreEqual('KIT', Card."No.".Value(), 'the host''s row after the step');
        Card.Lines.Filter.SetFilter("Component No.", 'SADDLE');
        Found := Card.Lines.First();
        Assert.AreEqual('after=T:SADDLE:4:No;', Fact('after', Found, SelectShown(Card)), 'the filtered row after the host step');
        Card.Close();
    end;

    [Test]
    procedure OpenView_SelectCard_HostFilterOtherRowBetweenFilters()
    var
        Host: Record "LT PFU Host";
        Card: TestPage "LT PFU Select Card";
        Found: Boolean;
    begin
        InitializeTwoHosts();
        Host.Get('KIT');
        Card.OpenView();
        Card.GoToRecord(Host);
        Card.Lines.Filter.SetFilter("Component No.", 'SADDLE');
        Found := Card.Lines.First();
        Card.Lines.Selected.SetValue(true);
        Assert.AreEqual('before=T:SADDLE:2:Yes;', Fact('before', Found, SelectShown(Card)), 'the filtered row before the host step');
        Card.Filter.SetFilter("No.", 'NUT');
        Assert.AreEqual('NUT', Card."No.".Value(), 'the host''s row after the step');
        Card.Lines.Filter.SetFilter("Component No.", 'SADDLE');
        Found := Card.Lines.First();
        Assert.AreEqual('after=T:SADDLE:3:No;', Fact('after', Found, SelectShown(Card)), 'the filtered row after the host step');
        Card.Close();
    end;

    [Test]
    procedure OpenView_SelectCard_HostFilterSameRowBetweenFilters()
    var
        Host: Record "LT PFU Host";
        Card: TestPage "LT PFU Select Card";
        Found: Boolean;
    begin
        InitializeTwoHosts();
        Host.Get('KIT');
        Card.OpenView();
        Card.GoToRecord(Host);
        Card.Lines.Filter.SetFilter("Component No.", 'SADDLE');
        Found := Card.Lines.First();
        Card.Lines.Selected.SetValue(true);
        Assert.AreEqual('before=T:SADDLE:2:Yes;', Fact('before', Found, SelectShown(Card)), 'the filtered row before the host step');
        Card.Filter.SetFilter("No.", 'KIT');
        Assert.AreEqual('KIT', Card."No.".Value(), 'the host''s row after the step');
        Card.Lines.Filter.SetFilter("Component No.", 'SADDLE');
        Found := Card.Lines.First();
        Assert.AreEqual('after=T:SADDLE:3:No;', Fact('after', Found, SelectShown(Card)), 'the filtered row after the host step');
        Card.Close();
    end;

    [Test]
    procedure OpenView_SelectCard_HostSetValueNoBetweenFilters()
    var
        Host: Record "LT PFU Host";
        Card: TestPage "LT PFU Select Card";
        Found: Boolean;
    begin
        InitializeTwoHosts();
        Host.Get('KIT');
        Card.OpenView();
        Card.GoToRecord(Host);
        Card.Lines.Filter.SetFilter("Component No.", 'SADDLE');
        Found := Card.Lines.First();
        Card.Lines.Selected.SetValue(true);
        Assert.AreEqual('before=T:SADDLE:2:Yes;', Fact('before', Found, SelectShown(Card)), 'the filtered row before the host step');
        Card."No.".SetValue('KIT2');
        Assert.AreEqual('KIT', Card."No.".Value(), 'the host''s row after the step');
        Card.Lines.Filter.SetFilter("Component No.", 'SADDLE');
        Found := Card.Lines.First();
        Assert.AreEqual('after=T:SADDLE:2:Yes;', Fact('after', Found, SelectShown(Card)), 'the filtered row after the host step');
        Card.Close();
    end;

    [Test]
    procedure OpenView_SelectCard_HostGoToRecordSameRowBetweenFilters()
    var
        Host: Record "LT PFU Host";
        Card: TestPage "LT PFU Select Card";
        Found: Boolean;
        Moved: Boolean;
    begin
        InitializeTwoHosts();
        Host.Get('KIT');
        Card.OpenView();
        Card.GoToRecord(Host);
        Card.Lines.Filter.SetFilter("Component No.", 'SADDLE');
        Found := Card.Lines.First();
        Card.Lines.Selected.SetValue(true);
        Assert.AreEqual('before=T:SADDLE:2:Yes;', Fact('before', Found, SelectShown(Card)), 'the filtered row before the host step');
        Moved := Card.GoToRecord(Host);
        Assert.IsTrue(Moved, 'what the host step returns');
        Assert.AreEqual('KIT', Card."No.".Value(), 'the host''s row after the step');
        Card.Lines.Filter.SetFilter("Component No.", 'SADDLE');
        Found := Card.Lines.First();
        Assert.AreEqual('after=T:SADDLE:3:No;', Fact('after', Found, SelectShown(Card)), 'the filtered row after the host step');
        Card.Close();
    end;

    // On the Round Card the first read of the part after the host step is AsInteger() or AssertEquals(), with no Value() of the
    //   part since before the step.

    [Test]
    procedure OpenEdit_RoundCard_Action_FirstReadIsAsInteger()
    var
        Host: Record "LT PFU Host";
        Card: TestPage "LT PFU Round Card";
    begin
        Initialize();
        Host.Get('KIT');
        Card.OpenEdit();
        Card.GoToRecord(Host);
        Card.Lines.Filter.SetFilter("Component No.", 'SADDLE');
        Assert.IsTrue(Card.Lines.First(), 'First() on the filtered part before the host step');
        Card.UpdateLines.Invoke();
        Assert.AreEqual(5, Card.Lines.Round.AsInteger(), 'AsInteger() as the first read after the host step');
    end;

    [Test]
    procedure OpenEdit_RoundCard_Action_FirstReadIsAssertEqualsRound()
    var
        Host: Record "LT PFU Host";
        Card: TestPage "LT PFU Round Card";
    begin
        Initialize();
        Host.Get('KIT');
        Card.OpenEdit();
        Card.GoToRecord(Host);
        Card.Lines.Filter.SetFilter("Component No.", 'SADDLE');
        Assert.IsTrue(Card.Lines.First(), 'First() on the filtered part before the host step');
        Card.UpdateLines.Invoke();
        Card.Lines.Round.AssertEquals(5);
    end;

    [Test]
    procedure OpenEdit_RoundCard_Action_FirstReadIsAssertEqualsOtherRound()
    var
        Host: Record "LT PFU Host";
        Card: TestPage "LT PFU Round Card";
    begin
        Initialize();
        Host.Get('KIT');
        Card.OpenEdit();
        Card.GoToRecord(Host);
        Card.Lines.Filter.SetFilter("Component No.", 'SADDLE');
        Assert.IsTrue(Card.Lines.First(), 'First() on the filtered part before the host step');
        Card.UpdateLines.Invoke();
        asserterror Card.Lines.Round.AssertEquals(999);
        Assert.AreEqual('AssertEquals for Field: Round Expected = ''999'', Actual = ''5''', GetLastErrorText(), 'the error text of the first read');
        Assert.AreEqual('TestAssertEquals', GetLastErrorCode(), 'the error code of the first read');
    end;

    [Test]
    procedure OpenEdit_RoundCard_Action_FirstReadIsAssertEqualsOtherComponent()
    var
        Host: Record "LT PFU Host";
        Card: TestPage "LT PFU Round Card";
    begin
        Initialize();
        Host.Get('KIT');
        Card.OpenEdit();
        Card.GoToRecord(Host);
        Card.Lines.Filter.SetFilter("Component No.", 'SADDLE');
        Assert.IsTrue(Card.Lines.First(), 'First() on the filtered part before the host step');
        Card.UpdateLines.Invoke();
        asserterror Card.Lines."Component No.".AssertEquals('NONE');
        Assert.AreEqual('AssertEquals for Field: Component No. Expected = ''NONE'', Actual = ''SADDLE''', GetLastErrorText(), 'the error text of the first read');
        Assert.AreEqual('TestAssertEquals', GetLastErrorCode(), 'the error code of the first read');
    end;

    [Test]
    procedure OpenEdit_RoundCard_HostGoToRecord_FirstReadIsAsInteger()
    var
        Host: Record "LT PFU Host";
        Card: TestPage "LT PFU Round Card";
    begin
        Initialize();
        Host.Get('KIT');
        Card.OpenEdit();
        Card.GoToRecord(Host);
        Card.Lines.Filter.SetFilter("Component No.", 'SADDLE');
        Assert.IsTrue(Card.Lines.First(), 'First() on the filtered part before the host step');
        Card.GoToRecord(Host);
        Assert.AreEqual(3, Card.Lines.Round.AsInteger(), 'AsInteger() as the first read after the host step');
    end;

    [Test]
    procedure OpenEdit_RoundCard_HostGoToRecord_FirstReadIsAssertEqualsRound()
    var
        Host: Record "LT PFU Host";
        Card: TestPage "LT PFU Round Card";
    begin
        Initialize();
        Host.Get('KIT');
        Card.OpenEdit();
        Card.GoToRecord(Host);
        Card.Lines.Filter.SetFilter("Component No.", 'SADDLE');
        Assert.IsTrue(Card.Lines.First(), 'First() on the filtered part before the host step');
        Card.GoToRecord(Host);
        Card.Lines.Round.AssertEquals(3);
    end;

    [Test]
    procedure OpenEdit_RoundCard_HostGoToRecord_FirstReadIsAssertEqualsOtherRound()
    var
        Host: Record "LT PFU Host";
        Card: TestPage "LT PFU Round Card";
    begin
        Initialize();
        Host.Get('KIT');
        Card.OpenEdit();
        Card.GoToRecord(Host);
        Card.Lines.Filter.SetFilter("Component No.", 'SADDLE');
        Assert.IsTrue(Card.Lines.First(), 'First() on the filtered part before the host step');
        Card.GoToRecord(Host);
        asserterror Card.Lines.Round.AssertEquals(999);
        Assert.AreEqual('AssertEquals for Field: Round Expected = ''999'', Actual = ''3''', GetLastErrorText(), 'the error text of the first read');
        Assert.AreEqual('TestAssertEquals', GetLastErrorCode(), 'the error code of the first read');
    end;

    [Test]
    procedure OpenEdit_RoundCard_HostGoToRecord_FirstReadIsAssertEqualsOtherComponent()
    var
        Host: Record "LT PFU Host";
        Card: TestPage "LT PFU Round Card";
    begin
        Initialize();
        Host.Get('KIT');
        Card.OpenEdit();
        Card.GoToRecord(Host);
        Card.Lines.Filter.SetFilter("Component No.", 'SADDLE');
        Assert.IsTrue(Card.Lines.First(), 'First() on the filtered part before the host step');
        Card.GoToRecord(Host);
        asserterror Card.Lines."Component No.".AssertEquals('NONE');
        Assert.AreEqual('AssertEquals for Field: Component No. Expected = ''NONE'', Actual = ''SADDLE''', GetLastErrorText(), 'the error text of the first read');
        Assert.AreEqual('TestAssertEquals', GetLastErrorCode(), 'the error code of the first read');
    end;

    [Test]
    procedure OpenView_RoundCard_Action_FirstReadIsAsInteger()
    var
        Host: Record "LT PFU Host";
        Card: TestPage "LT PFU Round Card";
    begin
        Initialize();
        Host.Get('KIT');
        Card.OpenView();
        Card.GoToRecord(Host);
        Card.Lines.Filter.SetFilter("Component No.", 'SADDLE');
        Assert.IsTrue(Card.Lines.First(), 'First() on the filtered part before the host step');
        Card.UpdateLines.Invoke();
        Assert.AreEqual(5, Card.Lines.Round.AsInteger(), 'AsInteger() as the first read after the host step');
    end;

    [Test]
    procedure OpenView_RoundCard_Action_FirstReadIsAssertEqualsRound()
    var
        Host: Record "LT PFU Host";
        Card: TestPage "LT PFU Round Card";
    begin
        Initialize();
        Host.Get('KIT');
        Card.OpenView();
        Card.GoToRecord(Host);
        Card.Lines.Filter.SetFilter("Component No.", 'SADDLE');
        Assert.IsTrue(Card.Lines.First(), 'First() on the filtered part before the host step');
        Card.UpdateLines.Invoke();
        Card.Lines.Round.AssertEquals(5);
    end;

    [Test]
    procedure OpenView_RoundCard_Action_FirstReadIsAssertEqualsOtherRound()
    var
        Host: Record "LT PFU Host";
        Card: TestPage "LT PFU Round Card";
    begin
        Initialize();
        Host.Get('KIT');
        Card.OpenView();
        Card.GoToRecord(Host);
        Card.Lines.Filter.SetFilter("Component No.", 'SADDLE');
        Assert.IsTrue(Card.Lines.First(), 'First() on the filtered part before the host step');
        Card.UpdateLines.Invoke();
        asserterror Card.Lines.Round.AssertEquals(999);
        Assert.AreEqual('AssertEquals for Field: Round Expected = ''999'', Actual = ''5''', GetLastErrorText(), 'the error text of the first read');
        Assert.AreEqual('TestAssertEquals', GetLastErrorCode(), 'the error code of the first read');
    end;

    [Test]
    procedure OpenView_RoundCard_Action_FirstReadIsAssertEqualsOtherComponent()
    var
        Host: Record "LT PFU Host";
        Card: TestPage "LT PFU Round Card";
    begin
        Initialize();
        Host.Get('KIT');
        Card.OpenView();
        Card.GoToRecord(Host);
        Card.Lines.Filter.SetFilter("Component No.", 'SADDLE');
        Assert.IsTrue(Card.Lines.First(), 'First() on the filtered part before the host step');
        Card.UpdateLines.Invoke();
        asserterror Card.Lines."Component No.".AssertEquals('NONE');
        Assert.AreEqual('AssertEquals for Field: Component No. Expected = ''NONE'', Actual = ''SADDLE''', GetLastErrorText(), 'the error text of the first read');
        Assert.AreEqual('TestAssertEquals', GetLastErrorCode(), 'the error code of the first read');
    end;

    [Test]
    procedure OpenView_RoundCard_HostGoToRecord_FirstReadIsAsInteger()
    var
        Host: Record "LT PFU Host";
        Card: TestPage "LT PFU Round Card";
    begin
        Initialize();
        Host.Get('KIT');
        Card.OpenView();
        Card.GoToRecord(Host);
        Card.Lines.Filter.SetFilter("Component No.", 'SADDLE');
        Assert.IsTrue(Card.Lines.First(), 'First() on the filtered part before the host step');
        Card.GoToRecord(Host);
        Assert.AreEqual(3, Card.Lines.Round.AsInteger(), 'AsInteger() as the first read after the host step');
    end;

    [Test]
    procedure OpenView_RoundCard_HostGoToRecord_FirstReadIsAssertEqualsRound()
    var
        Host: Record "LT PFU Host";
        Card: TestPage "LT PFU Round Card";
    begin
        Initialize();
        Host.Get('KIT');
        Card.OpenView();
        Card.GoToRecord(Host);
        Card.Lines.Filter.SetFilter("Component No.", 'SADDLE');
        Assert.IsTrue(Card.Lines.First(), 'First() on the filtered part before the host step');
        Card.GoToRecord(Host);
        Card.Lines.Round.AssertEquals(3);
    end;

    [Test]
    procedure OpenView_RoundCard_HostGoToRecord_FirstReadIsAssertEqualsOtherRound()
    var
        Host: Record "LT PFU Host";
        Card: TestPage "LT PFU Round Card";
    begin
        Initialize();
        Host.Get('KIT');
        Card.OpenView();
        Card.GoToRecord(Host);
        Card.Lines.Filter.SetFilter("Component No.", 'SADDLE');
        Assert.IsTrue(Card.Lines.First(), 'First() on the filtered part before the host step');
        Card.GoToRecord(Host);
        asserterror Card.Lines.Round.AssertEquals(999);
        Assert.AreEqual('AssertEquals for Field: Round Expected = ''999'', Actual = ''3''', GetLastErrorText(), 'the error text of the first read');
        Assert.AreEqual('TestAssertEquals', GetLastErrorCode(), 'the error code of the first read');
    end;

    [Test]
    procedure OpenView_RoundCard_HostGoToRecord_FirstReadIsAssertEqualsOtherComponent()
    var
        Host: Record "LT PFU Host";
        Card: TestPage "LT PFU Round Card";
    begin
        Initialize();
        Host.Get('KIT');
        Card.OpenView();
        Card.GoToRecord(Host);
        Card.Lines.Filter.SetFilter("Component No.", 'SADDLE');
        Assert.IsTrue(Card.Lines.First(), 'First() on the filtered part before the host step');
        Card.GoToRecord(Host);
        asserterror Card.Lines."Component No.".AssertEquals('NONE');
        Assert.AreEqual('AssertEquals for Field: Component No. Expected = ''NONE'', Actual = ''SADDLE''', GetLastErrorText(), 'the error text of the first read');
        Assert.AreEqual('TestAssertEquals', GetLastErrorCode(), 'the error code of the first read');
    end;
}
