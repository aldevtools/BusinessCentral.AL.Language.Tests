// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-runpagemode-property
// Scope: in-scope (Cloud)
// Fixtures used: Assert
// local object: the tables, pages and log codeunit are the facts the cells flip.
// Probe (al-runner 12785): a Document page opened with RunPageMode = Create, whose part shows another table. A field is
//   typed, then the same value is typed again, then an action is invoked. Flipped: a blank-key row in the part's table,
//   an action, First() or a read of the part between the two entries.
//   Each test asserts the whole log of page triggers and the stored rows.
// Not measured: a retype of another value; another page type; a validate trigger on the field.
// Measured on 28.5.

table 90030 "RPM RT Doc"
{
    DataClassification = SystemMetadata;
    fields { field(1; "No."; Code[10]) { } field(2; "Sell-to No."; Code[10]) { } field(3; "Ship Code"; Code[10]) { } }
    keys { key(PK; "No.") { Clustered = true; } }
}

table 90031 "RPM RT Host"
{
    DataClassification = SystemMetadata;
    fields { field(1; "No."; Code[10]) { } field(2; Name; Text[30]) { } }
    keys { key(PK; "No.") { Clustered = true; } }
}

codeunit 96150 "RPM RT Log"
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

    procedure Doc(Step: Text; var Rec: Record "RPM RT Doc")
    begin
        Add(StrSubstNo('%1 [%2,%3,%4]', Step, Rec."No.", Rec."Sell-to No.", Rec."Ship Code"));
    end;

    procedure Rows()
    var
        D: Record "RPM RT Doc";
        T: Text;
    begin
        if D.FindSet() then
            repeat
                T += StrSubstNo('[%1,%2,%3]', D."No.", D."Sell-to No.", D."Ship Code");
            until D.Next() = 0;
        Add('rows ' + T);
    end;
}

page 90030 "RPM RT Part"
{
    PageType = ListPart;
    SourceTable = "RPM RT Host";
    ApplicationArea = All;

    layout { area(Content) { repeater(R) { field(Name; Rec.Name) { } } } }
}

page 90031 "RPM RT Card"
{
    PageType = Document;
    SourceTable = "RPM RT Doc";
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            field(Sell; Rec."Sell-to No.") { }
            field(Ship; Rec."Ship Code") { }
        }
        area(FactBoxes) { part(Info; "RPM RT Part") { SubPageLink = "No." = field("Sell-to No."); } }
    }
    actions { area(Processing) { action(Act) { trigger OnAction() begin Log.Doc('act', Rec); end; } } }

    trigger OnNewRecord(BelowxRec: Boolean) begin Rec."Sell-to No." := 'P1'; Log.Doc('new', Rec); end;
    trigger OnAfterGetCurrRecord() begin Log.Doc('cur', Rec); end;
    trigger OnInsertRecord(BelowxRec: Boolean): Boolean begin Log.Doc('ins', Rec); exit(true); end;
    trigger OnModifyRecord(): Boolean begin Log.Doc('mod', Rec); exit(true); end;

    var
        Log: Codeunit "RPM RT Log";
}

page 90032 "RPM RT Launcher"
{
    PageType = Card;
    SourceTable = "RPM RT Host";
    ApplicationArea = All;

    layout { area(Content) { field("No."; Rec."No.") { } } }
    actions
    {
        area(Processing)
        {
            action(NewDoc) { RunObject = page "RPM RT Card"; RunPageMode = Create; }
        }
    }
}

codeunit 96151 "RPM Create Retype"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Log: Codeunit "RPM RT Log";

    // Steps: S type 'S1' into Ship, A invoke the action, F call First(), I read the part.
    local procedure Run(Steps: Text; BlankRow: Boolean; Expected: Text)
    var
        Host: Record "RPM RT Host";
        D: Record "RPM RT Doc";
        Launch: TestPage "RPM RT Launcher";
        P: TestPage "RPM RT Card";
        I: Integer;
    begin
        D.DeleteAll();
        Host.DeleteAll();
        if BlankRow then begin
            Host."No." := '';
            Host.Name := 'blank';
            Host.Insert();
        end;
        Host."No." := 'P3';
        Host.Name := 'three';
        Host.Insert();
        D."No." := 'D1';
        D."Sell-to No." := 'P3';
        D.Insert();
        Commit();
        Log.Reset();
        Launch.OpenView();
        P.Trap();
        Launch.NewDoc.Invoke();
        for I := 1 to StrLen(Steps) do
            case CopyStr(Steps, I, 1) of
                'F':
                    begin
                        Log.Add('> first');
                        P.First();
                    end;
                'I':
                    Log.Add('> part ' + P.Info.Name.Value);
                'S':
                    begin
                        Log.Add('> ship');
                        P.Ship.SetValue('S1');
                    end;
                'A':
                    begin
                        Log.Add('> action');
                        P.Act.Invoke();
                    end;
            end;
        Log.Rows();
        Assert.AreEqual(Expected, Log.Get(), 'log');
    end;

    [Test]
    procedure TypedTwice_NoBlankRow()
    begin
        Run('SASA', false, 'new [,P1,] | cur [,P1,] | > ship | ins [,P1,] | > action | mod [,P1,S1] | act [,P1,S1] | cur [,P1,S1] | > ship | > action | act [,P1,S1] | cur [,P1,S1] | rows [,P1,S1][D1,P3,] | ');
    end;

    [Test]
    procedure TypedTwice_BlankRow()
    begin
        Run('SASA', true, 'new [,P1,] | cur [,P1,] | > ship | ins [,P1,] | > action | mod [,P1,S1] | act [,P1,S1] | cur [,P1,S1] | > ship | > action | act [,P1,S1] | cur [,P1,S1] | rows [,P1,S1][D1,P3,] | ');
    end;

    [Test]
    procedure TypedAgainAfterFirst()
    begin
        Run('SFSA', true, 'new [,P1,] | cur [,P1,] | > ship | ins [,P1,] | > first | mod [,P1,S1] | cur [,P1,S1] | > ship | > action | act [,P1,S1] | cur [,P1,S1] | rows [,P1,S1][D1,P3,] | ');
    end;

    [Test]
    procedure TypedAgainAfterPartRead()
    begin
        Run('ISFSA', true, 'new [,P1,] | cur [,P1,] | > part  | > ship | ins [,P1,] | > first | mod [,P1,S1] | cur [,P1,S1] | > ship | > action | act [,P1,S1] | cur [,P1,S1] | rows [,P1,S1][D1,P3,] | ');
    end;
}
