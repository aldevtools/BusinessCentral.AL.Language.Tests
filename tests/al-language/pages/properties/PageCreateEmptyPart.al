// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/triggers-auto/page/devenv-onaftergetcurrrecord-page-trigger
// Scope: in-scope (Cloud)
// Fixtures used: Assert
// local object: the tables, the part with OnAfterGetCurrRecord, the host pages and the log codeunit are the facts the cells flip.
// Probe (al-runner 12785): a Create action opens a Document with a part and a FactBox, a Document with a FactBox, or a List,
//   whose part table holds a row of the blank key and no row for the value OnNewRecord sets. "partcur" is the part's
//   OnAfterGetCurrRecord. Steps: V read the controls, S SetValue on a plain field, F First, L Last, G GoToKey, A action.
//   Each test asserts the whole log of triggers, results, stored rows and values.
// Measured on 28.5.

table 88293 "RPM EP Host"
{
    DataClassification = SystemMetadata;
    fields { field(1; "No."; Code[10]) { } field(2; Name; Text[30]) { } }
    keys { key(PK; "No.") { Clustered = true; } }
}

table 88294 "RPM EP Doc"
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

codeunit 88296 "RPM EP Log"
{
    SingleInstance = true;

    var
        Entries: Text;

    procedure Reset()
    begin
        Entries := '';
    end;

    procedure Add(Entry: Text)
    begin
        Entries += Entry + ' | ';
    end;

    procedure Get(): Text
    begin
        exit(Entries);
    end;

    procedure Doc(Step: Text; var Rec: Record "RPM EP Doc")
    begin
        Add(StrSubstNo('%1 [%2,%3,%4]', Step, Rec."No.", Rec."Sell-to No.", Rec."Ship Code"));
    end;

    procedure Rows()
    var
        D: Record "RPM EP Doc";
        T: Text;
    begin
        if D.FindSet() then
            repeat
                T += StrSubstNo('[%1,%2,%3]', D."No.", D."Sell-to No.", D."Ship Code");
            until D.Next() = 0;
        Add('rows ' + T);
    end;
}

page 88294 "RPM EP Part"
{
    PageType = ListPart;
    SourceTable = "RPM EP Host";
    ApplicationArea = All;

    layout { area(Content) { repeater(R) { field(Name; Rec.Name) { } } } }

    trigger OnAfterGetCurrRecord() var Log: Codeunit "RPM EP Log"; begin Log.Add('partcur ' + Rec.Name); end;
}

page 88295 "RPM EP Both"
{
    PageType = Document;
    SourceTable = "RPM EP Doc";
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            field("No."; Rec."No.") { }
            field(Sell; Rec."Sell-to No.") { }
            field(Ship; Rec."Ship Code") { }
            part(Lines; "RPM EP Part") { SubPageLink = "No." = field("Sell-to No."); }
        }
        area(FactBoxes) { part(Info; "RPM EP Part") { SubPageLink = "No." = field("Sell-to No."); } }
    }
    actions { area(Processing) { action(Act) { trigger OnAction() begin Log.Doc('act', Rec); end; } } }

    trigger OnNewRecord(BelowxRec: Boolean) begin Rec."Sell-to No." := 'P1'; Log.Doc('new', Rec); end;
    trigger OnAfterGetCurrRecord() begin Log.Doc('cur', Rec); end;
    trigger OnInsertRecord(BelowxRec: Boolean): Boolean begin Log.Doc('ins', Rec); exit(true); end;
    trigger OnModifyRecord(): Boolean begin Log.Doc('mod', Rec); exit(true); end;

    var
        Log: Codeunit "RPM EP Log";
}

page 88296 "RPM EP Fact"
{
    PageType = Document;
    SourceTable = "RPM EP Doc";
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            field("No."; Rec."No.") { }
            field(Sell; Rec."Sell-to No.") { }
            field(Ship; Rec."Ship Code") { }
        }
        area(FactBoxes) { part(Info; "RPM EP Part") { SubPageLink = "No." = field("Sell-to No."); } }
    }
    actions { area(Processing) { action(Act) { trigger OnAction() begin Log.Doc('act', Rec); end; } } }

    trigger OnNewRecord(BelowxRec: Boolean) begin Rec."Sell-to No." := 'P1'; Log.Doc('new', Rec); end;
    trigger OnAfterGetCurrRecord() begin Log.Doc('cur', Rec); end;
    trigger OnInsertRecord(BelowxRec: Boolean): Boolean begin Log.Doc('ins', Rec); exit(true); end;
    trigger OnModifyRecord(): Boolean begin Log.Doc('mod', Rec); exit(true); end;

    var
        Log: Codeunit "RPM EP Log";
}

page 88297 "RPM EP List"
{
    PageType = List;
    SourceTable = "RPM EP Doc";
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
        area(FactBoxes) { part(Info; "RPM EP Part") { SubPageLink = "No." = field("Sell-to No."); } }
    }
    actions { area(Processing) { action(Act) { trigger OnAction() begin Log.Doc('act', Rec); end; } } }

    trigger OnNewRecord(BelowxRec: Boolean) begin Rec."Sell-to No." := 'P1'; Log.Doc('new', Rec); end;
    trigger OnAfterGetCurrRecord() begin Log.Doc('cur', Rec); end;
    trigger OnInsertRecord(BelowxRec: Boolean): Boolean begin Log.Doc('ins', Rec); exit(true); end;
    trigger OnModifyRecord(): Boolean begin Log.Doc('mod', Rec); exit(true); end;

    var
        Log: Codeunit "RPM EP Log";
}

page 88298 "RPM EP Launcher"
{
    PageType = Card;
    SourceTable = "RPM EP Host";
    ApplicationArea = All;

    layout { area(Content) { field("No."; Rec."No.") { } } }

    actions
    {
        area(Processing)
        {
            action(NewBoth) { RunObject = page "RPM EP Both"; RunPageMode = Create; }
            action(NewFact) { RunObject = page "RPM EP Fact"; RunPageMode = Create; }
            action(NewList) { RunObject = page "RPM EP List"; RunPageMode = Create; }
        }
    }
}

codeunit 88297 "RPM Create Empty Part"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Log: Codeunit "RPM EP Log";
        Seeded: Label 'rows [D1,P3,][D2,,][D3,P3,] | ', Locked = true;

    local procedure Seed(var L: TestPage "RPM EP Launcher")
    var
        Host: Record "RPM EP Host";
        Doc: Record "RPM EP Doc";
    begin
        Doc.DeleteAll();
        Host.DeleteAll();
        Host."No." := '';
        Host.Name := 'blank';
        Host.Insert();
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
        L.OpenEdit();
    end;

    local procedure Both(Steps: Text): Text
    var
        P: TestPage "RPM EP Both";
        L: TestPage "RPM EP Launcher";
        I: Integer;
    begin
        Seed(L);
        P.Trap();
        L.NewBoth.Invoke();
        for I := 1 to StrLen(Steps) do begin
            Log.Add('> ' + CopyStr(Steps, I, 1));
            case CopyStr(Steps, I, 1) of
                'F':
                    Log.Add(Format(P.First()));
                'L':
                    Log.Add(Format(P.Last()));
                'S':
                    P.Ship.SetValue('S1');
                'A':
                    P.Act.Invoke();
                'V':
                    Log.Add('value ' + P."No.".Value + ',' + P.Sell.Value + ',' + P.Ship.Value);
            end;
            Log.Rows();
        end;
        Log.Add('> close');
        P.Close();
        Log.Rows();
        exit(Log.Get());
    end;

    local procedure Fact(Steps: Text): Text
    var
        P: TestPage "RPM EP Fact";
        L: TestPage "RPM EP Launcher";
        I: Integer;
    begin
        Seed(L);
        P.Trap();
        L.NewFact.Invoke();
        for I := 1 to StrLen(Steps) do begin
            Log.Add('> ' + CopyStr(Steps, I, 1));
            case CopyStr(Steps, I, 1) of
                'L':
                    Log.Add(Format(P.Last()));
                'S':
                    P.Ship.SetValue('S1');
                'A':
                    P.Act.Invoke();
            end;
            Log.Rows();
        end;
        Log.Add('> close');
        P.Close();
        Log.Rows();
        exit(Log.Get());
    end;

    local procedure List(Steps: Text): Text
    var
        P: TestPage "RPM EP List";
        L: TestPage "RPM EP Launcher";
        I: Integer;
    begin
        Seed(L);
        P.Trap();
        L.NewList.Invoke();
        for I := 1 to StrLen(Steps) do begin
            Log.Add('> ' + CopyStr(Steps, I, 1));
            case CopyStr(Steps, I, 1) of
                'G':
                    Log.Add(Format(P.GoToKey('D1')));
                'V':
                    Log.Add('value ' + P."No.".Value + ',' + P.Sell.Value + ',' + P.Ship.Value);
            end;
            Log.Rows();
        end;
        Log.Add('> close');
        P.Close();
        Log.Rows();
        exit(Log.Get());
    end;

    local procedure OpenBoth(): Text
    begin
        exit('new [,P1,] | cur [,P1,] | partcur  | partcur  | partcur  | partcur  | ');
    end;

    [Test]
    procedure Open_Only()
    begin
        Assert.AreEqual(OpenBoth() + '> V | value ,P1, | ' + Seeded + '> close | ' + Seeded, Both('V'), 'log');
    end;

    [Test]
    procedure B_SA()
    begin
        Assert.AreEqual(
            OpenBoth() + '> S | ins [,P1,] | rows [,P1,][D1,P3,][D2,,][D3,P3,] | > A | mod [,P1,S1] | act [,P1,S1] | cur [,P1,S1] | ' +
            'partcur  | partcur  | partcur  | partcur  | rows [,P1,S1][D1,P3,][D2,,][D3,P3,] | > close | rows [,P1,S1][D1,P3,][D2,,][D3,P3,] | ',
            Both('SA'), 'log');
    end;

    [Test]
    procedure B_LV()
    begin
        Assert.AreEqual(OpenBoth() + '> L | No | ' + Seeded + '> V | value ,P1, | ' + Seeded + '> close | ' + Seeded, Both('LV'), 'log');
    end;

    [Test]
    procedure B_SFSA()
    begin
        Assert.AreEqual(
            OpenBoth() + '> S | ins [,P1,] | rows [,P1,][D1,P3,][D2,,][D3,P3,] | > F | mod [,P1,S1] | cur [,P1,S1] | Yes | ' +
            'rows [,P1,S1][D1,P3,][D2,,][D3,P3,] | > S | rows [,P1,S1][D1,P3,][D2,,][D3,P3,] | > A | act [,P1,S1] | cur [,P1,S1] | ' +
            'partcur  | partcur  | partcur  | partcur  | rows [,P1,S1][D1,P3,][D2,,][D3,P3,] | > close | rows [,P1,S1][D1,P3,][D2,,][D3,P3,] | ',
            Both('SFSA'), 'log');
    end;

    [Test]
    procedure M_GV()
    begin
        Assert.AreEqual(
            'new [,P1,] | cur [,P1,] | partcur  | > G | No | ' + Seeded + '> V | value ,P1, | ' + Seeded + '> close | ' + Seeded,
            List('GV'), 'log');
    end;

    [Test]
    procedure K_LSA()
    begin
        Assert.AreEqual(
            'new [,P1,] | cur [,P1,] | partcur  | > L | No | ' + Seeded + '> S | ins [,P1,] | rows [,P1,][D1,P3,][D2,,][D3,P3,] | ' +
            '> A | mod [,P1,S1] | act [,P1,S1] | cur [,P1,S1] | partcur  | rows [,P1,S1][D1,P3,][D2,,][D3,P3,] | ' +
            '> close | rows [,P1,S1][D1,P3,][D2,,][D3,P3,] | ',
            Fact('LSA'), 'log');
    end;
}
