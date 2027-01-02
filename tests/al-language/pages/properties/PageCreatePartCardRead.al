// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-runpagemode-property
// Scope: in-scope (Cloud)
// Fixtures used: Assert
// local object: the tables and pages are the facts the cells flip.
// Probe (al-runner 12785): reads of a CardPart on the new row a RunPageMode = Create action with a RunPageLink started. The
//   host is a Document page with a list part and a CardPart, linked to a host field that OnNewRecord sets.
//   Flipped: the area of the two parts, a read of the list part before, a typed host key, a typed host field, a typed value
//   of the linked field, a part row of the blank key, a second read, and the property that is read.
//   Each step adds the count of part rows and the stored hosts.
//   Result: the CardPart shows the row of the linked value in every cell. A read of a CardPart in the content area stores
//   the new host, a read of one in the FactBoxes does not.
// Not measured: a link value left blank; a read after a write into a part or an action of a part.
// Measured on 28.5.

table 96644 "RPM CR Row"
{
    DataClassification = SystemMetadata;
    fields { field(1; "No."; Code[10]) { } field(2; Name; Code[10]) { } }
    keys { key(PK; "No.") { Clustered = true; } }
}

table 96645 "RPM CR Doc"
{
    DataClassification = SystemMetadata;
    fields { field(1; "No."; Code[10]) { } field(2; "Sell-to No."; Code[10]) { } field(3; Memo; Code[10]) { } }
    keys { key(PK; "No.") { Clustered = true; } }
}

page 96644 "RPM CR Fact"
{
    PageType = CardPart;
    SourceTable = "RPM CR Row";
    ApplicationArea = All;

    layout { area(Content) { field(Plain; Rec.Name) { } } }
}

page 96645 "RPM CR Lines"
{
    PageType = ListPart;
    SourceTable = "RPM CR Row";
    ApplicationArea = All;

    layout { area(Content) { repeater(R) { field("No."; Rec."No.") { } field(Plain; Rec.Name) { } } } }
}

page 96646 "RPM CR Content List"
{
    PageType = Document;
    SourceTable = "RPM CR Doc";
    SourceTableView = order(descending);
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            field("No."; Rec."No.") { }
            field(Sell; Rec."Sell-to No.") { }
            field(Memo; Rec.Memo) { }
            part(Lines; "RPM CR Lines") { SubPageLink = "No." = field("Sell-to No."); }
        }
        area(FactBoxes) { part(Info; "RPM CR Fact") { SubPageLink = "No." = field("Sell-to No."); } }
    }

    trigger OnNewRecord(BelowxRec: Boolean) begin Rec."Sell-to No." := 'H2'; end;
}

page 96647 "RPM CR Fact List"
{
    PageType = Document;
    SourceTable = "RPM CR Doc";
    SourceTableView = order(descending);
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            field("No."; Rec."No.") { }
            field(Sell; Rec."Sell-to No.") { }
            field(Memo; Rec.Memo) { }
        }
        area(FactBoxes)
        {
            part(Lines; "RPM CR Lines") { SubPageLink = "No." = field("Sell-to No."); }
            part(Info; "RPM CR Fact") { SubPageLink = "No." = field("Sell-to No."); }
        }
    }

    trigger OnNewRecord(BelowxRec: Boolean) begin Rec."Sell-to No." := 'H2'; end;
}

page 96648 "RPM CR Content Card"
{
    PageType = Document;
    SourceTable = "RPM CR Doc";
    SourceTableView = order(descending);
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            field("No."; Rec."No.") { }
            field(Sell; Rec."Sell-to No.") { }
            field(Memo; Rec.Memo) { }
            part(Info; "RPM CR Fact") { SubPageLink = "No." = field("Sell-to No."); }
        }
        area(FactBoxes) { part(Lines; "RPM CR Lines") { SubPageLink = "No." = field("Sell-to No."); } }
    }

    trigger OnNewRecord(BelowxRec: Boolean) begin Rec."Sell-to No." := 'H2'; end;
}

page 96649 "RPM CR Launcher"
{
    PageType = Card;
    SourceTable = "RPM CR Row";
    ApplicationArea = All;

    layout { area(Content) { field("No."; Rec."No.") { } } }
    actions
    {
        area(Processing)
        {
            action(ContentList) { RunObject = page "RPM CR Content List"; RunPageLink = "Sell-to No." = field("No."); RunPageMode = Create; }
            action(FactList) { RunObject = page "RPM CR Fact List"; RunPageLink = "Sell-to No." = field("No."); RunPageMode = Create; }
            action(ContentCard) { RunObject = page "RPM CR Content Card"; RunPageLink = "Sell-to No." = field("No."); RunPageMode = Create; }
        }
    }
}

// Steps, one letter each: K types the host key, M a host field, S the linked host field, C closes. CardPart: R reads the value,
// c Caption, v Visible, e Editable, n Enabled. List part: q reads the value, d Editable.
codeunit 96644 "RPM Create Part Card Read"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;

    local procedure Launch(BlankRow: Boolean; var L: TestPage "RPM CR Launcher")
    var
        R: Record "RPM CR Row";
        D: Record "RPM CR Doc";
    begin
        D.DeleteAll();
        R.DeleteAll();
        if BlankRow then
            Row('', 'B');
        Row('H2', 'H');
        Row('H3', 'T');
        Commit();
        L.OpenView();
        L.GoToKey('H2');
    end;

    local procedure Row(No: Code[10]; Name: Code[10])
    var
        R: Record "RPM CR Row";
    begin
        R."No." := No;
        R.Name := Name;
        R.Insert();
    end;

    local procedure State(): Text
    var
        R: Record "RPM CR Row";
        D: Record "RPM CR Doc";
        T: Text;
    begin
        T := '(' + Format(R.Count());
        if D.FindSet() then
            repeat
                T += StrSubstNo('[%1,%2,%3]', D."No.", D."Sell-to No.", D.Memo);
            until D.Next() = 0;
        exit(T + ')');
    end;

    local procedure ContentList(BlankRow: Boolean; Steps: Text; Expected: Text)
    var
        L: TestPage "RPM CR Launcher";
        P: TestPage "RPM CR Content List";
        T: Text;
        I: Integer;
    begin
        Launch(BlankRow, L);
        P.Trap();
        L.ContentList.Invoke();
        for I := 1 to StrLen(Steps) do begin
            T += ' ' + CopyStr(Steps, I, 1) + ':';
            case CopyStr(Steps, I, 1) of
                'K': P."No.".SetValue('A1');
                'M': P.Memo.SetValue('M1');
                'S': P.Sell.SetValue('H3');
                'R': T += P.Info.Plain.Value;
                'c': T += P.Info.Plain.Caption;
                'v': T += Format(P.Info.Plain.Visible());
                'e': T += Format(P.Info.Plain.Editable());
                'n': T += Format(P.Info.Plain.Enabled());
                'q': T += P.Lines.Plain.Value;
                'd': T += Format(P.Lines.Plain.Editable());
                'C': P.Close();
            end;
            T += State();
        end;
        Assert.AreEqual(Expected, CopyStr(T, 2), 'steps');
    end;

    local procedure FactList(BlankRow: Boolean; Steps: Text; Expected: Text)
    var
        L: TestPage "RPM CR Launcher";
        P: TestPage "RPM CR Fact List";
        T: Text;
        I: Integer;
    begin
        Launch(BlankRow, L);
        P.Trap();
        L.FactList.Invoke();
        for I := 1 to StrLen(Steps) do begin
            T += ' ' + CopyStr(Steps, I, 1) + ':';
            case CopyStr(Steps, I, 1) of
                'K': P."No.".SetValue('A1');
                'M': P.Memo.SetValue('M1');
                'S': P.Sell.SetValue('H3');
                'R': T += P.Info.Plain.Value;
                'c': T += P.Info.Plain.Caption;
                'v': T += Format(P.Info.Plain.Visible());
                'e': T += Format(P.Info.Plain.Editable());
                'n': T += Format(P.Info.Plain.Enabled());
                'q': T += P.Lines.Plain.Value;
                'd': T += Format(P.Lines.Plain.Editable());
                'C': P.Close();
            end;
            T += State();
        end;
        Assert.AreEqual(Expected, CopyStr(T, 2), 'steps');
    end;

    local procedure ContentCard(BlankRow: Boolean; Steps: Text; Expected: Text)
    var
        L: TestPage "RPM CR Launcher";
        P: TestPage "RPM CR Content Card";
        T: Text;
        I: Integer;
    begin
        Launch(BlankRow, L);
        P.Trap();
        L.ContentCard.Invoke();
        for I := 1 to StrLen(Steps) do begin
            T += ' ' + CopyStr(Steps, I, 1) + ':';
            case CopyStr(Steps, I, 1) of
                'K': P."No.".SetValue('A1');
                'S': P.Sell.SetValue('H3');
                'R': T += P.Info.Plain.Value;
                'c': T += P.Info.Plain.Caption;
                'v': T += Format(P.Info.Plain.Visible());
                'e': T += Format(P.Info.Plain.Editable());
                'n': T += Format(P.Info.Plain.Enabled());
                'q': T += P.Lines.Plain.Value;
                'C': P.Close();
            end;
            T += State();
        end;
        Assert.AreEqual(Expected, CopyStr(T, 2), 'steps');
    end;

    // List part in the content area, CardPart in the FactBoxes.
    [Test] procedure ContentList_Read() begin ContentList(false, 'RC', 'R:H(2) C:(2)'); end;
    [Test] procedure ContentList_ReadTwice() begin ContentList(false, 'RRC', 'R:H(2) R:H(2) C:(2)'); end;
    [Test] procedure ContentList_ListRead_Read() begin ContentList(false, 'qRC', 'q:H(2[,H2,]) R:H(2[,H2,]) C:(2[,H2,])'); end;
    [Test] procedure ContentList_Key_Read() begin ContentList(false, 'KRC', 'K:(2) R:H(2) C:(2[A1,H2,])'); end;
    [Test] procedure ContentList_Memo_Read() begin ContentList(false, 'MRC', 'M:(2[,H2,]) R:H(2[,H2,]) C:(2[,H2,M1])'); end;
    [Test] procedure ContentList_Linked_Read() begin ContentList(false, 'SRC', 'S:(2[,H2,]) R:T(2[,H2,]) C:(2[,H3,])'); end;
    [Test] procedure ContentList_Blank_Key_Read() begin ContentList(true, 'KRC', 'K:(3) R:H(3) C:(3[A1,H2,])'); end;
    [Test] procedure ContentList_Key_Properties() begin ContentList(false, 'KcvenC', 'K:(2) c:Name(2) v:Yes(2) e:No(2) n:Yes(2) C:(2[A1,H2,])'); end;

    // Both parts in the FactBoxes.
    [Test] procedure FactList_Read() begin FactList(false, 'RC', 'R:H(2) C:(2)'); end;
    [Test] procedure FactList_ListRead_Read() begin FactList(false, 'qRC', 'q:H(2) R:H(2) C:(2)'); end;
    [Test] procedure FactList_Blank_ListRead_Read() begin FactList(true, 'qRC', 'q:H(3) R:H(3) C:(3)'); end;
    [Test] procedure FactList_Read_ListRead_Read() begin FactList(false, 'RqRC', 'R:H(2) q:H(2) R:H(2) C:(2)'); end;
    [Test] procedure FactList_ListRead_Properties() begin FactList(false, 'qcvenC', 'q:H(2) c:Name(2) v:Yes(2) e:No(2) n:Yes(2) C:(2)'); end;
    [Test] procedure FactList_ListEditable_Read() begin FactList(false, 'dRC', 'd:No(2) R:H(2) C:(2)'); end;
    [Test] procedure FactList_Properties() begin FactList(false, 'cvenC', 'c:Name(2) v:Yes(2) e:No(2) n:Yes(2) C:(2)'); end;
    [Test] procedure FactList_Key_Read() begin FactList(false, 'KRC', 'K:(2) R:H(2) C:(2[A1,H2,])'); end;
    [Test] procedure FactList_Blank_Key_Read() begin FactList(true, 'KRC', 'K:(3) R:H(3) C:(3[A1,H2,])'); end;
    [Test] procedure FactList_Key_Properties() begin FactList(false, 'KcvenC', 'K:(2) c:Name(2) v:Yes(2) e:No(2) n:Yes(2) C:(2[A1,H2,])'); end;
    [Test] procedure FactList_Key_ListRead_Read() begin FactList(false, 'KqRC', 'K:(2) q:H(2) R:H(2) C:(2[A1,H2,])'); end;
    [Test] procedure FactList_ListRead_Key_Read() begin FactList(false, 'qKRC', 'q:H(2) K:(2) R:H(2) C:(2[A1,H2,])'); end;
    [Test] procedure FactList_Read_Key_Read() begin FactList(false, 'RKRC', 'R:H(2) K:(2) R:H(2) C:(2[A1,H2,])'); end;
    [Test] procedure FactList_Memo_Read() begin FactList(false, 'MRC', 'M:(2[,H2,]) R:H(2[,H2,]) C:(2[,H2,M1])'); end;
    [Test] procedure FactList_Linked_Read() begin FactList(false, 'SRC', 'S:(2[,H2,]) R:T(2[,H2,]) C:(2[,H3,])'); end;
    [Test] procedure FactList_Read_Linked_Read() begin FactList(false, 'RSRC', 'R:H(2) S:(2[,H2,]) R:T(2[,H2,]) C:(2[,H3,])'); end;
    [Test] procedure FactList_Blank_Linked_Read() begin FactList(true, 'SRC', 'S:(3[,H2,]) R:T(3[,H2,]) C:(3[,H3,])'); end;

    // CardPart in the content area, list part in the FactBoxes.
    [Test] procedure ContentCard_Read() begin ContentCard(false, 'RC', 'R:H(2[,H2,]) C:(2[,H2,])'); end;
    [Test] procedure ContentCard_ReadTwice() begin ContentCard(false, 'RRC', 'R:H(2[,H2,]) R:H(2[,H2,]) C:(2[,H2,])'); end;
    [Test] procedure ContentCard_ListRead_Read() begin ContentCard(false, 'qRC', 'q:H(2) R:H(2[,H2,]) C:(2[,H2,])'); end;
    [Test] procedure ContentCard_Key_Read() begin ContentCard(false, 'KRC', 'K:(2) R:H(2[A1,H2,]) C:(2[A1,H2,])'); end;
    [Test] procedure ContentCard_Blank_Key_Read() begin ContentCard(true, 'KRC', 'K:(3) R:H(3[A1,H2,]) C:(3[A1,H2,])'); end;
    [Test] procedure ContentCard_Linked_Read() begin ContentCard(false, 'SRC', 'S:(2[,H2,]) R:T(2[,H3,]) C:(2[,H3,])'); end;
    [Test] procedure ContentCard_Key_Properties() begin ContentCard(false, 'KcvenC', 'K:(2) c:Name(2[A1,H2,]) v:Yes(2[A1,H2,]) e:Yes(2[A1,H2,]) n:Yes(2[A1,H2,]) C:(2[A1,H2,])'); end;
    [Test] procedure ContentCard_Properties() begin ContentCard(false, 'cvenC', 'c:Name(2[,H2,]) v:Yes(2[,H2,]) e:Yes(2[,H2,]) n:Yes(2[,H2,]) C:(2[,H2,])'); end;
}
