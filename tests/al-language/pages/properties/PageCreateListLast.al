// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testpage/testpage-last-method
// Scope: in-scope (Cloud)
// Fixtures used: Assert
// local object: the tables, pages and log codeunit are the facts of the cell.
// Probe (al-runner 12785): a List opened with RunPageMode = Create, while its table holds a row with a blank link value
//   and its FactBox table holds no row of the new key. The test calls Last() and reads the values.
//   It asserts the whole log of triggers, the Last() result, the shown values and the stored rows.
// Not measured: a List whose table holds no row with a blank link value.
// Measured on 28.5.

table 90006 "RPM LL Host"
{
    DataClassification = SystemMetadata;
    fields { field(1; "No."; Code[10]) { } field(2; Name; Text[30]) { } }
    keys { key(PK; "No.") { Clustered = true; } }
}

table 90007 "RPM LL Doc"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; "No."; Code[10]) { }
        field(2; "Sell-to No."; Code[10]) { }
        field(3; "Ship Code"; Code[10]) { }
    }
    keys { key(PK; "No.") { Clustered = true; } }
}

codeunit 96069 "RPM LL Log"
{
    SingleInstance = true;

    var
        Entries: TextBuilder;

    procedure Reset()
    begin
        Entries.Clear();
    end;

    procedure Add(Entry: Text)
    begin
        Entries.Append(Entry);
        Entries.Append(' | ');
    end;

    procedure Get(): Text
    begin
        exit(Entries.ToText());
    end;

    procedure Doc(Step: Text; var Rec: Record "RPM LL Doc")
    begin
        Add(StrSubstNo('%1 [%2,%3,%4]', Step, Rec."No.", Rec."Sell-to No.", Rec."Ship Code"));
    end;

    procedure Rows()
    var
        D: Record "RPM LL Doc";
        T: Text;
    begin
        if D.FindSet() then
            repeat
                T += StrSubstNo('[%1,%2,%3]', D."No.", D."Sell-to No.", D."Ship Code");
            until D.Next() = 0;
        Add('rows ' + T);
    end;
}

page 90011 "RPM LL Part"
{
    PageType = ListPart;
    SourceTable = "RPM LL Host";
    ApplicationArea = All;

    layout { area(Content) { repeater(R) { field(Name; Rec.Name) { } } } }

    trigger OnAfterGetCurrRecord() var Log: Codeunit "RPM LL Log"; begin Log.Add('partcur ' + Rec.Name); end;
}

page 90012 "RPM LL List"
{
    PageType = List;
    SourceTable = "RPM LL Doc";
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            repeater(R)
            {
                field("No."; Rec."No.") { }
                field(Sell; Rec."Sell-to No.") { }
                field(Ship; Rec."Ship Code") { }
            }
        }
        area(FactBoxes) { part(Info; "RPM LL Part") { SubPageLink = "No." = field("Sell-to No."); } }
    }
    actions { area(Processing) { action(Act) { trigger OnAction() begin Log.Doc('act', Rec); end; } } }

    trigger OnNewRecord(BelowxRec: Boolean) begin Rec."Sell-to No." := 'P1'; Log.Doc('new', Rec); end;
    trigger OnAfterGetCurrRecord() begin Log.Doc('cur', Rec); end;
    trigger OnInsertRecord(BelowxRec: Boolean): Boolean begin Log.Doc('ins', Rec); exit(true); end;
    trigger OnModifyRecord(): Boolean begin Log.Doc('mod', Rec); exit(true); end;

    var
        Log: Codeunit "RPM LL Log";
}

page 90013 "RPM LL Launcher"
{
    PageType = Card;
    SourceTable = "RPM LL Host";
    ApplicationArea = All;

    layout { area(Content) { field("No."; Rec."No.") { } } }
    actions
    {
        area(Processing)
        {
            action(NewList) { RunObject = page "RPM LL List"; RunPageMode = Create; }
        }
    }
}

codeunit 96070 "RPM Create List Last"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Log: Codeunit "RPM LL Log";

    local procedure Seed()
    var
        Host: Record "RPM LL Host";
        Doc: Record "RPM LL Doc";
    begin
        Doc.DeleteAll();
        Host.DeleteAll();
        Host."No." := 'P3';
        Host.Name := 'three';
        Host.Insert();
        Doc."No." := 'D1';
        Doc."Sell-to No." := 'P3';
        Doc.Insert();
        Doc."No." := 'D2';
        Doc."Sell-to No." := '';
        Doc.Insert();
        Doc."No." := 'D3';
        Doc."Sell-to No." := 'P3';
        Doc.Insert();
        Commit();
        Log.Reset();
    end;

    [Test]
    procedure List_BlankKeyRow_LastAnswersNo()
    var
        L: TestPage "RPM LL Launcher";
        P: TestPage "RPM LL List";
    begin
        Seed();
        L.OpenEdit();
        P.Trap();
        L.NewList.Invoke();
        Log.Add('> L');
        Log.Add(Format(P.Last()));
        Log.Rows();
        Log.Add('> V');
        Log.Add('value ' + P."No.".Value + ',' + P.Sell.Value + ',' + P.Ship.Value);
        Log.Rows();
        Log.Add('> close');
        P.Close();
        Log.Rows();
        Assert.AreEqual(
            'new [,P1,] | cur [,P1,] | partcur  | > L | new [,P1,] | cur [,P1,] | new [,P1,] | cur [,P1,] | No | ' +
            'rows [D1,P3,][D2,,][D3,P3,] | > V | value ,P1, | rows [D1,P3,][D2,,][D3,P3,] | > close | ' +
            'rows [D1,P3,][D2,,][D3,P3,] | ', Log.Get(), 'log');
    end;
}
