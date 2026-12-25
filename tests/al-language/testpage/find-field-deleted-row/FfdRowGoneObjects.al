// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testpage/testpage-gotokey-method
// Scope: in-scope
// Fixtures used: LT FFD Row (68003), LT FFD Log (68008), LT FFD Part (68009)
// Probe: written against a local BC 28.5 service tier; every literal asserted below is what that tier produced. Other BC versions are checked by the corpus CI matrix.
// Claim: objects of the tests in FfdRowGoneTests.al: a card with its own row triggers, a list with a part, and the test data.

page 68064 "LT FFD GCard"
{
    PageType = Card;
    SourceTable = "LT FFD Row";
    layout
    {
        area(Content)
        {
            field("Code"; Rec."Code") { ApplicationArea = All; }
            field(Descr; Rec.Descr) { ApplicationArea = All; }
        }
    }

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "LT FFD Log";
    begin
        Log.Add('G:' + Rec."Code");
    end;

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "LT FFD Log";
    begin
        Log.Add('C:' + Rec."Code");
    end;
}

page 68065 "LT FFD PartList"
{
    PageType = List;
    SourceTable = "LT FFD Row";
    layout
    {
        area(Content)
        {
            repeater(R)
            {
                field("Code"; Rec."Code") { ApplicationArea = All; }
                field(Descr; Rec.Descr) { ApplicationArea = All; }
            }
            part(Sub; "LT FFD Part") { ApplicationArea = All; }
        }
    }
}

codeunit 68033 "LT FFD Row Gone Data"
{
    procedure Rows(Codes: Text)
    var
        Row: Record "LT FFD Row";
        C: Text;
    begin
        Row.DeleteAll();
        foreach C in Codes.Split(',') do begin
            Row."Code" := CopyStr(C, 1, 10);
            Row.Descr := CopyStr(LowerCase(C), 1, 30);
            Row.Insert();
        end;
        Commit();
        ClearLastError();
    end;

    procedure Remove(var Row: Record "LT FFD Row"; At: Text; NewKey: Text)
    begin
        Row.Get(At);
        case NewKey of
            '':
                Row.Delete();
            At:
                ; // the row stays
            else
                Row.Rename(NewKey);
        end;
        Commit();
    end;
}
