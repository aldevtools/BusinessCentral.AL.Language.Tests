// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-runpagemode-property
// Scope: in-scope (Cloud)
// Fixtures used: Assert
// local object: the tables and pages are the facts the cells flip.
// Probe (al-runner 12785): Editable() of a part, and of a field of it, on the new row a RunPageMode = Create action started.
//   The host is a Document page with one part in the content area and one in the FactBoxes, both linked to the same host
//   field. Flipped: list parts or card parts, the linked field set by OnNewRecord or blank, a part row of the blank key,
//   an action with a RunPageLink or without one, and the host key or another host field typed before the read.
//   Result: the FactBox part and its field answer No in every cell, before and after the typing. The content part and its
//   field answer Yes; the field of a content card part without a row answers No.
//   The number in brackets is the count of stored hosts after the step: a read of the content part stores the new host.
// Not measured: a part whose link is a const or a filter; a part without a link; a List host.
// Measured on 28.5.

table 96631 "RPM CE Row"
{
    DataClassification = SystemMetadata;
    fields { field(1; "No."; Code[10]) { } field(2; Name; Code[10]) { } }
    keys { key(PK; "No.") { Clustered = true; } }
}

table 96632 "RPM CE Doc"
{
    DataClassification = SystemMetadata;
    fields { field(1; "No."; Code[10]) { } field(2; "Sell-to No."; Code[10]) { } field(3; Memo; Code[10]) { } }
    keys { key(PK; "No.") { Clustered = true; } }
}

page 96631 "RPM CE Fact"
{
    PageType = CardPart;
    SourceTable = "RPM CE Row";
    ApplicationArea = All;

    layout { area(Content) { field(Plain; Rec.Name) { } } }
}

page 96632 "RPM CE Lines"
{
    PageType = ListPart;
    SourceTable = "RPM CE Row";
    ApplicationArea = All;

    layout { area(Content) { repeater(R) { field("No."; Rec."No.") { } field(Plain; Rec.Name) { } } } }
}

page 96633 "RPM CE Lists Set"
{
    PageType = Document;
    SourceTable = "RPM CE Doc";
    SourceTableView = order(descending);
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            field("No."; Rec."No.") { }
            field(Memo; Rec.Memo) { }
            part(Lines; "RPM CE Lines") { SubPageLink = "No." = field("Sell-to No."); }
        }
        area(FactBoxes) { part(Info; "RPM CE Lines") { SubPageLink = "No." = field("Sell-to No."); } }
    }

    trigger OnNewRecord(BelowxRec: Boolean) begin Rec."Sell-to No." := 'H2'; end;
}

page 96634 "RPM CE Lists Blank"
{
    PageType = Document;
    SourceTable = "RPM CE Doc";
    SourceTableView = order(descending);
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            field("No."; Rec."No.") { }
            field(Memo; Rec.Memo) { }
            part(Lines; "RPM CE Lines") { SubPageLink = "No." = field("Sell-to No."); }
        }
        area(FactBoxes) { part(Info; "RPM CE Lines") { SubPageLink = "No." = field("Sell-to No."); } }
    }
}

page 96635 "RPM CE Cards Set"
{
    PageType = Document;
    SourceTable = "RPM CE Doc";
    SourceTableView = order(descending);
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            field("No."; Rec."No.") { }
            field(Memo; Rec.Memo) { }
            part(Lines; "RPM CE Fact") { SubPageLink = "No." = field("Sell-to No."); }
        }
        area(FactBoxes) { part(Info; "RPM CE Fact") { SubPageLink = "No." = field("Sell-to No."); } }
    }

    trigger OnNewRecord(BelowxRec: Boolean) begin Rec."Sell-to No." := 'H2'; end;
}

page 96636 "RPM CE Cards Blank"
{
    PageType = Document;
    SourceTable = "RPM CE Doc";
    SourceTableView = order(descending);
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            field("No."; Rec."No.") { }
            field(Memo; Rec.Memo) { }
            part(Lines; "RPM CE Fact") { SubPageLink = "No." = field("Sell-to No."); }
        }
        area(FactBoxes) { part(Info; "RPM CE Fact") { SubPageLink = "No." = field("Sell-to No."); } }
    }
}

page 96637 "RPM CE Launcher"
{
    PageType = Card;
    SourceTable = "RPM CE Row";
    ApplicationArea = All;

    layout { area(Content) { field("No."; Rec."No.") { } } }
    actions
    {
        area(Processing)
        {
            action(ListsSet) { RunObject = page "RPM CE Lists Set"; RunPageLink = "Sell-to No." = field("No."); RunPageMode = Create; }
            action(ListsBlank) { RunObject = page "RPM CE Lists Blank"; RunPageLink = "Sell-to No." = field("No."); RunPageMode = Create; }
            action(CardsSet) { RunObject = page "RPM CE Cards Set"; RunPageLink = "Sell-to No." = field("No."); RunPageMode = Create; }
            action(CardsBlank) { RunObject = page "RPM CE Cards Blank"; RunPageLink = "Sell-to No." = field("No."); RunPageMode = Create; }
            action(PlainSet) { RunObject = page "RPM CE Lists Set"; RunPageMode = Create; }
            action(PlainBlank) { RunObject = page "RPM CE Lists Blank"; RunPageMode = Create; }
        }
    }
}

// Steps, one letter each: K types the host key, M another host field; the others read Editable(): b of the FactBox field,
// B of the FactBox part, d of the field of the content part, D of the content part.
codeunit 96631 "RPM Create Part Editable"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;

    local procedure Launch(BlankRow: Boolean; var L: TestPage "RPM CE Launcher")
    var
        R: Record "RPM CE Row";
        D: Record "RPM CE Doc";
    begin
        D.DeleteAll();
        R.DeleteAll();
        if BlankRow then
            Row('', 'B');
        Row('H2', 'H');
        Commit();
        L.OpenView();
        L.GoToKey('H2');
    end;

    local procedure Row(No: Code[10]; Name: Code[10])
    var
        R: Record "RPM CE Row";
    begin
        R."No." := No;
        R.Name := Name;
        R.Insert();
    end;

    local procedure Hosts(): Text
    var
        D: Record "RPM CE Doc";
    begin
        exit('(' + Format(D.Count()) + ')');
    end;

    local procedure ListsSet(Plain: Boolean; BlankRow: Boolean; Steps: Text; Expected: Text)
    var
        L: TestPage "RPM CE Launcher";
        P: TestPage "RPM CE Lists Set";
        T: Text;
        I: Integer;
    begin
        Launch(BlankRow, L);
        P.Trap();
        if Plain then
            L.PlainSet.Invoke()
        else
            L.ListsSet.Invoke();
        for I := 1 to StrLen(Steps) do begin
            T += ' ' + CopyStr(Steps, I, 1) + ':';
            case CopyStr(Steps, I, 1) of
                'K': P."No.".SetValue('A1');
                'M': P.Memo.SetValue('M1');
                'b': T += Format(P.Info.Plain.Editable());
                'B': T += Format(P.Info.Editable());
                'd': T += Format(P.Lines.Plain.Editable());
                'D': T += Format(P.Lines.Editable());
            end;
            T += Hosts();
        end;
        Assert.AreEqual(Expected, CopyStr(T, 2), 'steps');
    end;

    local procedure ListsBlank(Plain: Boolean; BlankRow: Boolean; Steps: Text; Expected: Text)
    var
        L: TestPage "RPM CE Launcher";
        P: TestPage "RPM CE Lists Blank";
        T: Text;
        I: Integer;
    begin
        Launch(BlankRow, L);
        P.Trap();
        if Plain then
            L.PlainBlank.Invoke()
        else
            L.ListsBlank.Invoke();
        for I := 1 to StrLen(Steps) do begin
            T += ' ' + CopyStr(Steps, I, 1) + ':';
            case CopyStr(Steps, I, 1) of
                'K': P."No.".SetValue('A1');
                'M': P.Memo.SetValue('M1');
                'b': T += Format(P.Info.Plain.Editable());
                'B': T += Format(P.Info.Editable());
                'd': T += Format(P.Lines.Plain.Editable());
                'D': T += Format(P.Lines.Editable());
            end;
            T += Hosts();
        end;
        Assert.AreEqual(Expected, CopyStr(T, 2), 'steps');
    end;

    local procedure CardsSet(Steps: Text; Expected: Text)
    var
        L: TestPage "RPM CE Launcher";
        P: TestPage "RPM CE Cards Set";
        T: Text;
        I: Integer;
    begin
        Launch(false, L);
        P.Trap();
        L.CardsSet.Invoke();
        for I := 1 to StrLen(Steps) do begin
            T += ' ' + CopyStr(Steps, I, 1) + ':';
            case CopyStr(Steps, I, 1) of
                'K': P."No.".SetValue('A1');
                'b': T += Format(P.Info.Plain.Editable());
                'B': T += Format(P.Info.Editable());
                'd': T += Format(P.Lines.Plain.Editable());
                'D': T += Format(P.Lines.Editable());
            end;
            T += Hosts();
        end;
        Assert.AreEqual(Expected, CopyStr(T, 2), 'steps');
    end;

    local procedure CardsBlank(BlankRow: Boolean; Steps: Text; Expected: Text)
    var
        L: TestPage "RPM CE Launcher";
        P: TestPage "RPM CE Cards Blank";
        T: Text;
        I: Integer;
    begin
        Launch(BlankRow, L);
        P.Trap();
        L.CardsBlank.Invoke();
        for I := 1 to StrLen(Steps) do begin
            T += ' ' + CopyStr(Steps, I, 1) + ':';
            case CopyStr(Steps, I, 1) of
                'K': P."No.".SetValue('A1');
                'b': T += Format(P.Info.Plain.Editable());
                'B': T += Format(P.Info.Editable());
                'd': T += Format(P.Lines.Plain.Editable());
                'D': T += Format(P.Lines.Editable());
            end;
            T += Hosts();
        end;
        Assert.AreEqual(Expected, CopyStr(T, 2), 'steps');
    end;

    // List parts, action with a RunPageLink.
    [Test] procedure ListsSet_Fact() begin ListsSet(false, false, 'b', 'b:No(0)'); end;
    [Test] procedure ListsSet_FactPart() begin ListsSet(false, false, 'B', 'B:No(0)'); end;
    [Test] procedure ListsSet_Key_Fact() begin ListsSet(false, false, 'Kb', 'K:(0) b:No(0)'); end;
    [Test] procedure ListsSet_Key_FactPart() begin ListsSet(false, false, 'KB', 'K:(0) B:No(0)'); end;
    [Test] procedure ListsSet_Memo_Fact() begin ListsSet(false, false, 'Mb', 'M:(1) b:No(1)'); end;
    [Test] procedure ListsSet_Content() begin ListsSet(false, false, 'd', 'd:Yes(1)'); end;
    [Test] procedure ListsSet_ContentPart() begin ListsSet(false, false, 'D', 'D:Yes(1)'); end;
    [Test] procedure ListsSet_Key_Content() begin ListsSet(false, false, 'Kd', 'K:(0) d:Yes(1)'); end;
    [Test] procedure ListsBlank_Fact() begin ListsBlank(false, false, 'b', 'b:No(0)'); end;
    [Test] procedure ListsBlank_FactPart() begin ListsBlank(false, false, 'B', 'B:No(0)'); end;
    [Test] procedure ListsBlank_Key_Fact() begin ListsBlank(false, false, 'Kb', 'K:(0) b:No(0)'); end;
    [Test] procedure ListsBlank_Row_Fact() begin ListsBlank(false, true, 'b', 'b:No(0)'); end;
    [Test] procedure ListsBlank_Row_Key_Fact() begin ListsBlank(false, true, 'Kb', 'K:(0) b:No(0)'); end;
    [Test] procedure ListsBlank_Content() begin ListsBlank(false, false, 'd', 'd:Yes(1)'); end;
    [Test] procedure ListsBlank_Row_Content() begin ListsBlank(false, true, 'd', 'd:Yes(1)'); end;
    [Test] procedure ListsBlank_Key_Content() begin ListsBlank(false, false, 'Kd', 'K:(0) d:Yes(1)'); end;

    // List parts, action with RunPageMode = Create alone.
    [Test] procedure PlainSet_Fact() begin ListsSet(true, false, 'b', 'b:No(0)'); end;
    [Test] procedure PlainSet_Key_Fact() begin ListsSet(true, false, 'Kb', 'K:(0) b:No(0)'); end;
    [Test] procedure PlainSet_Memo_Fact() begin ListsSet(true, false, 'Mb', 'M:(1) b:No(1)'); end;
    [Test] procedure PlainSet_BlankRow_Key_Fact() begin ListsSet(true, true, 'Kb', 'K:(0) b:No(0)'); end;
    [Test] procedure PlainBlank_Fact() begin ListsBlank(true, false, 'b', 'b:No(0)'); end;
    [Test] procedure PlainBlank_Row_Fact() begin ListsBlank(true, true, 'b', 'b:No(0)'); end;
    [Test] procedure PlainBlank_Key_Fact() begin ListsBlank(true, false, 'Kb', 'K:(0) b:No(0)'); end;
    [Test] procedure PlainBlank_Memo_Fact() begin ListsBlank(true, false, 'Mb', 'M:(1) b:No(1)'); end;
    [Test] procedure PlainBlank_Row_Key_Fact() begin ListsBlank(true, true, 'Kb', 'K:(0) b:No(0)'); end;

    // Card parts, action with a RunPageLink.
    [Test] procedure CardsSet_Fact() begin CardsSet('b', 'b:No(0)'); end;
    [Test] procedure CardsSet_FactPart() begin CardsSet('B', 'B:No(0)'); end;
    [Test] procedure CardsSet_Key_FactPart() begin CardsSet('KB', 'K:(0) B:No(0)'); end;
    [Test] procedure CardsSet_Content() begin CardsSet('d', 'd:Yes(1)'); end;
    [Test] procedure CardsSet_ContentPart() begin CardsSet('D', 'D:Yes(1)'); end;
    [Test] procedure CardsSet_Key_Content() begin CardsSet('Kd', 'K:(0) d:Yes(1)'); end;
    [Test] procedure CardsBlank_Fact() begin CardsBlank(false, 'b', 'b:No(0)'); end;
    [Test] procedure CardsBlank_Row_Fact() begin CardsBlank(true, 'b', 'b:No(0)'); end;
    [Test] procedure CardsBlank_Row_Key_Fact() begin CardsBlank(true, 'Kb', 'K:(0) b:No(0)'); end;
    [Test] procedure CardsBlank_Content() begin CardsBlank(false, 'd', 'd:No(1)'); end;
    [Test] procedure CardsBlank_Row_Content() begin CardsBlank(true, 'd', 'd:Yes(1)'); end;
    [Test] procedure CardsBlank_Key_Content() begin CardsBlank(false, 'Kd', 'K:(0) d:No(1)'); end;
}
