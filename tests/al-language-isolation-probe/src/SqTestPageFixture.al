namespace ALLanguage.IsolationProbe;

// Fixtures of the TestPage cells of SqTestPageAfterCommit.al (AL Runner issue 9473): a list page over "LT SQM Row"
// (the card page is "LT SQM Row Card" of SqMixedAccessFixture.al) and a reader of the row descriptions that the
// TestPages set. No SingleInstance codeunit: every cell codeunit asserts its own readings.

page 79585 "LT SQM Row List"
{
    PageType = List;
    SourceTable = "LT SQM Row";
    ApplicationArea = All;
    UsageCategory = None;
    Editable = true;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("Key"; Rec."Key") { ApplicationArea = All; }
                field(Description; Rec.Description) { ApplicationArea = All; }
            }
        }
    }
}

codeunit 79585 "LT SQM TestPage Read"
{
    // The rows of "LT SQM Row" that have a description, as Key:Description in key order, or 'none'.
    procedure Descriptions(): Text
    var
        Row: Record "LT SQM Row";
        Result: Text;
    begin
        Row.SetFilter(Description, '<>%1', '');
        if Row.FindSet() then
            repeat
                if Result <> '' then
                    Result += ',';
                Result += Row."Key" + ':' + Row.Description;
            until Row.Next() = 0;
        if Result = '' then
            exit('none');
        exit(Result);
    end;
}
