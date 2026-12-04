// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testpage/testpage-data-type
// Scope: in-scope
// Fixtures used: Probe Observer (69160); own objects table 74573, pages 74574 - 74578, codeunits 74579 - 74580
// Probe: al-runner PR 10282 review. StaleUpdateNewLine.al shows that after a failed control OnValidate on the untouched new-row line
//   of an empty view the TestPage reads blank controls and Next returns false. These cells change one fact of that shape at a time,
//   on copies of its Worksheet (the batch to open is set by the test): which control fails, the page code, rows in the view, the page
//   as a ListPart in a card, a temporary source table. Ws_EmptyBatch_Boom is the base shape on these objects.
//   Log: B:start/B:error around the failing Boom, D: the Description OnValidate, L.No: the table OnValidate of "No.", R: OnAfterGetRecord,
//   C: OnAfterGetCurrRecord, N: OnNewRecord, I: OnInsertRecord, L.OnInsert/L.OnModify: table triggers.
// Facts (measured on BC 27.5, 28.5 and 29.0, the same on all three):
//   - Base shape on these objects, the bare page (no record triggers, Boom only errors), the ListPart in a card and the temporary
//     source table: after the failed Boom every control reads blank, Next returns false, nothing is stored.
//   - A failed field-bound control (the table OnValidate of "No." or the page OnValidate of Description) does not blank the page:
//     "Line No." reads 0, the failed value is gone, Next returns false. The same on the new-row line below rows.
//   - With rows in the view the failed Boom does not blank the page: on stored row B2/10000 the row stays and Next moves to 20000;
//     on the new-row line below the rows (P.New()) the page reads stored row B2/10000 again (R, C) and Next moves to 20000.
// BC versions: 27, 28, 29

table 74573 "LT FUG Line"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Batch Name"; Code[10]) { }
        field(2; "Line No."; Integer) { }
        field(3; "No."; Code[20])
        {
            trigger OnValidate()
            begin
                Log.Add('L.No:' + "No.");
                if "No." = 'BOOM' then
                    Error('LT FUG field boom');
            end;
        }
        field(4; Description; Text[30]) { }
    }
    keys
    {
        key(PK; "Batch Name", "Line No.") { Clustered = true; }
    }

    trigger OnInsert()
    begin
        Log.Add('L.OnInsert:' + "Batch Name" + '/' + Format("Line No."));
    end;

    trigger OnModify()
    begin
        Log.Add('L.OnModify:' + "Batch Name" + '/' + Format("Line No.") + '/' + Description);
    end;

    var
        Log: Codeunit "LT FUG Log";
}

// The base Worksheet of StaleUpdateNewLine.al without the batch control: it opens on the batch the test sets (B3 is empty).
// Boom fails always; Description has a page OnValidate that fails on BOOM; "No." fails on BOOM in the table.
page 74574 "LT FUG Worksheet"
{
    PageType = Worksheet;
    SourceTable = "LT FUG Line";
    AutoSplitKey = true;
    DelayedInsert = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(Header)
            {
                field(Boom; Boom)
                {
                    ApplicationArea = All;
                    Caption = 'Boom';

                    trigger OnValidate()
                    begin
                        Log.Add('B:start ' + Format(Rec."Line No."));
                        Log.Add('B:error');
                        Error('LT FUG boom');
                    end;
                }
            }
            repeater(Lines)
            {
                field("Line No."; Rec."Line No.")
                {
                    ApplicationArea = All;
                }
                field("No."; Rec."No.")
                {
                    ApplicationArea = All;
                }
                field(Description; Rec.Description)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Log.Add('D:' + Rec.Description);
                        if Rec.Description = 'BOOM' then
                            Error('LT FUG control boom');
                    end;
                }
            }
        }
    }

    trigger OnOpenPage()
    begin
        CurrentBatch := Log.StartBatch();
        SetBatch();
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Add('R:' + Rec."Batch Name" + '/' + Format(Rec."Line No."));
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('C:' + Rec."Batch Name" + '/' + Format(Rec."Line No."));
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        Log.Add('N:' + Rec."Batch Name" + '/' + Format(Rec."Line No.") + ' below=' + Format(BelowxRec));
    end;

    trigger OnModifyRecord(): Boolean
    begin
        Log.Add('M:' + Rec."Batch Name" + '/' + Format(Rec."Line No.") + '/' + Rec.Description + ' x=' + xRec."Batch Name" + '/' + Format(xRec."Line No."));
        exit(true);
    end;

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    begin
        Log.Add('I:' + Rec."Batch Name" + '/' + Format(Rec."Line No."));
        exit(true);
    end;

    local procedure SetBatch()
    begin
        Rec.FilterGroup := 2;
        Rec.SetRange("Batch Name", CurrentBatch);
        Rec.FilterGroup := 0;
        if Rec.Find('-') then;
    end;

    var
        Log: Codeunit "LT FUG Log";
        CurrentBatch: Code[10];
        Boom: Integer;
}

// Other page code: no record triggers and no log; OnOpenPage sets the filter, Boom only raises an error.
page 74575 "LT FUG Bare Worksheet"
{
    PageType = Worksheet;
    SourceTable = "LT FUG Line";
    AutoSplitKey = true;
    DelayedInsert = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(Header)
            {
                field(Boom; Boom)
                {
                    ApplicationArea = All;
                    Caption = 'Boom';

                    trigger OnValidate()
                    begin
                        Error('LT FUG boom');
                    end;
                }
            }
            repeater(Lines)
            {
                field("Line No."; Rec."Line No.")
                {
                    ApplicationArea = All;
                }
                field("No."; Rec."No.")
                {
                    ApplicationArea = All;
                }
                field(Description; Rec.Description)
                {
                    ApplicationArea = All;
                }
            }
        }
    }

    trigger OnOpenPage()
    begin
        Rec.FilterGroup := 2;
        Rec.SetRange("Batch Name", 'B3');
        Rec.FilterGroup := 0;
    end;

    var
        Boom: Integer;
}

// The LT FUG Worksheet with a temporary source table (it starts empty).
page 74576 "LT FUG Temp Worksheet"
{
    PageType = Worksheet;
    SourceTable = "LT FUG Line";
    SourceTableTemporary = true;
    AutoSplitKey = true;
    DelayedInsert = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(Header)
            {
                field(Boom; Boom)
                {
                    ApplicationArea = All;
                    Caption = 'Boom';

                    trigger OnValidate()
                    begin
                        Log.Add('B:start ' + Format(Rec."Line No."));
                        Log.Add('B:error');
                        Error('LT FUG boom');
                    end;
                }
            }
            repeater(Lines)
            {
                field("Line No."; Rec."Line No.")
                {
                    ApplicationArea = All;
                }
                field("No."; Rec."No.")
                {
                    ApplicationArea = All;
                }
                field(Description; Rec.Description)
                {
                    ApplicationArea = All;
                }
            }
        }
    }

    trigger OnOpenPage()
    begin
        CurrentBatch := Log.StartBatch();
        SetBatch();
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Add('R:' + Rec."Batch Name" + '/' + Format(Rec."Line No."));
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('C:' + Rec."Batch Name" + '/' + Format(Rec."Line No."));
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        Log.Add('N:' + Rec."Batch Name" + '/' + Format(Rec."Line No.") + ' below=' + Format(BelowxRec));
    end;

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    begin
        Log.Add('I:' + Rec."Batch Name" + '/' + Format(Rec."Line No."));
        exit(true);
    end;

    local procedure SetBatch()
    begin
        Rec.FilterGroup := 2;
        Rec.SetRange("Batch Name", CurrentBatch);
        Rec.FilterGroup := 0;
        if Rec.Find('-') then;
    end;

    var
        Log: Codeunit "LT FUG Log";
        CurrentBatch: Code[10];
        Boom: Integer;
}

// The LT FUG Worksheet body as a ListPart.
page 74577 "LT FUG Part"
{
    PageType = ListPart;
    SourceTable = "LT FUG Line";
    AutoSplitKey = true;
    DelayedInsert = true;
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            group(Header)
            {
                field(Boom; Boom)
                {
                    ApplicationArea = All;
                    Caption = 'Boom';

                    trigger OnValidate()
                    begin
                        Log.Add('B:start ' + Format(Rec."Line No."));
                        Log.Add('B:error');
                        Error('LT FUG boom');
                    end;
                }
            }
            repeater(Lines)
            {
                field("Line No."; Rec."Line No.")
                {
                    ApplicationArea = All;
                }
                field("No."; Rec."No.")
                {
                    ApplicationArea = All;
                }
                field(Description; Rec.Description)
                {
                    ApplicationArea = All;
                }
            }
        }
    }

    trigger OnOpenPage()
    begin
        CurrentBatch := Log.StartBatch();
        SetBatch();
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Add('R:' + Rec."Batch Name" + '/' + Format(Rec."Line No."));
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('C:' + Rec."Batch Name" + '/' + Format(Rec."Line No."));
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        Log.Add('N:' + Rec."Batch Name" + '/' + Format(Rec."Line No.") + ' below=' + Format(BelowxRec));
    end;

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    begin
        Log.Add('I:' + Rec."Batch Name" + '/' + Format(Rec."Line No."));
        exit(true);
    end;

    local procedure SetBatch()
    begin
        Rec.FilterGroup := 2;
        Rec.SetRange("Batch Name", CurrentBatch);
        Rec.FilterGroup := 0;
        if Rec.Find('-') then;
    end;

    var
        Log: Codeunit "LT FUG Log";
        CurrentBatch: Code[10];
        Boom: Integer;
}

// A card without a source table that hosts LT FUG Part.
page 74578 "LT FUG Host"
{
    PageType = Card;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            part(Lines; "LT FUG Part")
            {
                ApplicationArea = All;
            }
        }
    }
}

// The log of the LT FUG pages and the batch they open on. Used by test codeunit 74580 only.
codeunit 74579 "LT FUG Log"
{
    SingleInstance = true;

    var
        Entries: Text;
        Batch: Code[10];

    procedure Add(Entry: Text)
    begin
        if Entries <> '' then
            Entries += ';';
        Entries += Entry;
    end;

    procedure Take() Result: Text
    begin
        Result := Entries;
        Entries := '';
    end;

    procedure SetStartBatch(NewBatch: Code[10])
    begin
        Batch := NewBatch;
    end;

    procedure StartBatch(): Code[10]
    begin
        exit(Batch);
    end;
}

codeunit 74580 "LT FUG Failed Step Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT FUG Log";

    local procedure Seed(StartBatch: Code[10])
    var
        Line: Record "LT FUG Line";
    begin
        Line.DeleteAll();
        AddLine('B1', 10000, 'A');
        AddLine('B2', 10000, 'B');
        AddLine('B2', 20000, 'D');
        Log.SetStartBatch(StartBatch);
        Log.Take();
    end;

    local procedure AddLine(Batch: Code[10]; LineNo: Integer; No: Code[20])
    var
        Line: Record "LT FUG Line";
    begin
        Line."Batch Name" := Batch;
        Line."Line No." := LineNo;
        Line."No." := No;
        Line.Description := 'd' + No;
        Line.Insert();
    end;

    local procedure StoredLines(): Text
    var
        Line: Record "LT FUG Line";
        Result: Text;
    begin
        if Line.FindSet() then
            repeat
                Result += Line."Batch Name" + '/' + Format(Line."Line No.") + '/' + Line."No." + '/' + Line.Description + ';';
            until Line.Next() = 0;
        exit(Result);
    end;

    // Step 0: Boom.SetValue(1); 1: "No.".SetValue('BOOM') (the table field OnValidate errors); 2: Description.SetValue('BOOM') (the page control OnValidate errors).
    [TryFunction]
    local procedure TryFail(var P: TestPage "LT FUG Worksheet"; Step: Integer)
    begin
        case Step of
            0:
                P.Boom.SetValue(1);
            1:
                P."No.".SetValue('BOOM');
            2:
                P.Description.SetValue('BOOM');
        end;
    end;

    // Opens LT FUG Worksheet on StartBatch, optionally moves to the new-row line with P.New(), then runs the failing step.
    local procedure RunWs(StartBatch: Code[10]; WithNew: Boolean; Step: Integer)
    var
        P: TestPage "LT FUG Worksheet";
        Ok: Boolean;
    begin
        Seed(StartBatch);
        P.OpenEdit();
        Observer.Observe('open', P."Line No.".Value() + '/' + P."No.".Value() + ':' + Log.Take());
        if WithNew then begin
            P.New();
            Observer.Observe('new', P."Line No.".Value() + '/' + P."No.".Value() + ':' + Log.Take());
        end;
        Ok := TryFail(P, Step);
        Observer.Observe('fail', Format(Ok));
        if not Ok then
            Observer.ObserveError('fail error');
        Observer.Observe('fail log', Log.Take());
        Observer.Observe('after fail', P."Line No.".Value() + '/' + P."No.".Value() + '/' + P.Description.Value() + ':' + Log.Take());
        Observer.Observe('stored after fail', StoredLines());
        Observer.Observe('next', Format(P.Next()) + '/' + P."Line No.".Value() + '/' + P."No.".Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('close log', Log.Take());
        Observer.Observe('stored', StoredLines());
    end;

    [TryFunction]
    local procedure TryBoomBare(var P: TestPage "LT FUG Bare Worksheet")
    begin
        P.Boom.SetValue(1);
    end;

    [TryFunction]
    local procedure TryBoomTemp(var P: TestPage "LT FUG Temp Worksheet")
    begin
        P.Boom.SetValue(1);
    end;

    [TryFunction]
    local procedure TryBoomPart(var P: TestPage "LT FUG Host")
    begin
        P.Lines.Boom.SetValue(1);
    end;

    // Control: the base shape on the LT FUG objects (new-row line of the empty batch B3, Boom fails).
    [Test]
    procedure Ws_EmptyBatch_Boom()
    begin
        RunWs('B3', false, 0);
        Observer.Expect('open', '0/:N:B3/0 below=Yes;C:B3/0;N:B3/0 below=Yes;C:B3/0');
        Observer.Expect('fail', 'No');
        Observer.Expect('fail error|text', 'Validation error for Field: Boom,  Message = ''LT FUG boom''');
        Observer.Expect('fail error|code', 'TestValidation');
        Observer.Expect('fail log', 'B:start 0;B:error');
        Observer.Expect('after fail', '//:');
        Observer.Expect('stored after fail', 'B1/10000/A/dA;B2/10000/B/dB;B2/20000/D/dD;');
        Observer.Expect('next', 'No//:');
        Observer.Expect('close log', '');
        Observer.Expect('stored', 'B1/10000/A/dA;B2/10000/B/dB;B2/20000/D/dD;');
        Observer.Verify();
    end;

    // The failed step is a field-bound control: the table field OnValidate of "No." errors.
    [Test]
    procedure Ws_EmptyBatch_TableFieldError()
    begin
        RunWs('B3', false, 1);
        Observer.Expect('open', '0/:N:B3/0 below=Yes;C:B3/0;N:B3/0 below=Yes;C:B3/0');
        Observer.Expect('fail', 'No');
        Observer.Expect('fail error|text', 'Validation error for Field: No.,  Message = ''LT FUG field boom''');
        Observer.Expect('fail error|code', 'TestValidation');
        Observer.Expect('fail log', 'L.No:BOOM');
        Observer.Expect('after fail', '0//:');
        Observer.Expect('stored after fail', 'B1/10000/A/dA;B2/10000/B/dB;B2/20000/D/dD;');
        Observer.Expect('next', 'No/0/:');
        Observer.Expect('close log', '');
        Observer.Expect('stored', 'B1/10000/A/dA;B2/10000/B/dB;B2/20000/D/dD;');
        Observer.Verify();
    end;

    // The failed step is a field-bound control: the page control OnValidate of Description errors.
    [Test]
    procedure Ws_EmptyBatch_PageFieldError()
    begin
        RunWs('B3', false, 2);
        Observer.Expect('open', '0/:N:B3/0 below=Yes;C:B3/0;N:B3/0 below=Yes;C:B3/0');
        Observer.Expect('fail', 'No');
        Observer.Expect('fail error|text', 'Validation error for Field: Description,  Message = ''LT FUG control boom''');
        Observer.Expect('fail error|code', 'TestValidation');
        Observer.Expect('fail log', 'D:BOOM');
        Observer.Expect('after fail', '0//:');
        Observer.Expect('stored after fail', 'B1/10000/A/dA;B2/10000/B/dB;B2/20000/D/dD;');
        Observer.Expect('next', 'No/0/:');
        Observer.Expect('close log', '');
        Observer.Expect('stored', 'B1/10000/A/dA;B2/10000/B/dB;B2/20000/D/dD;');
        Observer.Verify();
    end;

    // Rows in the view: the page opens on batch B2 and stands on stored row B2/10000 when Boom fails.
    [Test]
    procedure Ws_RowsBatch_OnRow_Boom()
    begin
        RunWs('B2', false, 0);
        Observer.Expect('open', '10000/B:R:B2/10000;R:B2/20000;R:B2/10000;R:B2/10000;C:B2/10000');
        Observer.Expect('fail', 'No');
        Observer.Expect('fail error|text', 'Validation error for Field: Boom,  Message = ''LT FUG boom''');
        Observer.Expect('fail error|code', 'TestValidation');
        Observer.Expect('fail log', 'B:start 10000;B:error');
        Observer.Expect('after fail', '10000/B/dB:');
        Observer.Expect('stored after fail', 'B1/10000/A/dA;B2/10000/B/dB;B2/20000/D/dD;');
        Observer.Expect('next', 'Yes/20000/D:R:B2/20000;R:B2/20000;C:B2/20000');
        Observer.Expect('close log', '');
        Observer.Expect('stored', 'B1/10000/A/dA;B2/10000/B/dB;B2/20000/D/dD;');
        Observer.Verify();
    end;

    // Rows in the view: the page opens on batch B2, P.New() moves to the new-row line, then Boom fails.
    [Test]
    procedure Ws_RowsBatch_NewLine_Boom()
    begin
        RunWs('B2', true, 0);
        Observer.Expect('open', '10000/B:R:B2/10000;R:B2/20000;R:B2/10000;R:B2/10000;C:B2/10000');
        Observer.Expect('new', '0/:N:B2/0 below=Yes;C:B2/0');
        Observer.Expect('fail', 'No');
        Observer.Expect('fail error|text', 'Validation error for Field: Boom,  Message = ''LT FUG boom''');
        Observer.Expect('fail error|code', 'TestValidation');
        Observer.Expect('fail log', 'B:start 0;B:error;R:B2/10000;R:B2/10000;C:B2/10000');
        Observer.Expect('after fail', '10000/B/dB:');
        Observer.Expect('stored after fail', 'B1/10000/A/dA;B2/10000/B/dB;B2/20000/D/dD;');
        Observer.Expect('next', 'Yes/20000/D:R:B2/20000;R:B2/20000;C:B2/20000');
        Observer.Expect('close log', '');
        Observer.Expect('stored', 'B1/10000/A/dA;B2/10000/B/dB;B2/20000/D/dD;');
        Observer.Verify();
    end;

    // Rows in the view: on the new-row line below the rows of B2, the table field OnValidate of "No." errors.
    [Test]
    procedure Ws_RowsBatch_NewLine_TableFieldError()
    begin
        RunWs('B2', true, 1);
        Observer.Expect('open', '10000/B:R:B2/10000;R:B2/20000;R:B2/10000;R:B2/10000;C:B2/10000');
        Observer.Expect('new', '0/:N:B2/0 below=Yes;C:B2/0');
        Observer.Expect('fail', 'No');
        Observer.Expect('fail error|text', 'Validation error for Field: No.,  Message = ''LT FUG field boom''');
        Observer.Expect('fail error|code', 'TestValidation');
        Observer.Expect('fail log', 'L.No:BOOM');
        Observer.Expect('after fail', '0//:');
        Observer.Expect('stored after fail', 'B1/10000/A/dA;B2/10000/B/dB;B2/20000/D/dD;');
        Observer.Expect('next', 'No/0/:');
        Observer.Expect('close log', '');
        Observer.Expect('stored', 'B1/10000/A/dA;B2/10000/B/dB;B2/20000/D/dD;');
        Observer.Verify();
    end;

    // Other page code: a page without record triggers whose Boom OnValidate only errors, on the new-row line of the empty batch B3.
    [Test]
    procedure Bare_EmptyBatch_Boom()
    var
        P: TestPage "LT FUG Bare Worksheet";
        Ok: Boolean;
    begin
        Seed('B3');
        P.OpenEdit();
        Observer.Observe('open', P."Line No.".Value() + '/' + P."No.".Value());
        Ok := TryBoomBare(P);
        Observer.Observe('fail', Format(Ok));
        if not Ok then
            Observer.ObserveError('fail error');
        Observer.Observe('after fail', P."Line No.".Value() + '/' + P."No.".Value() + '/' + P.Description.Value());
        Observer.Observe('stored after fail', StoredLines());
        Observer.Observe('next', Format(P.Next()) + '/' + P."Line No.".Value() + '/' + P."No.".Value());
        P.Close();
        Observer.Observe('stored', StoredLines());
        Observer.Expect('open', '0/');
        Observer.Expect('fail', 'No');
        Observer.Expect('fail error|text', 'Validation error for Field: Boom,  Message = ''LT FUG boom''');
        Observer.Expect('fail error|code', 'TestValidation');
        Observer.Expect('after fail', '//');
        Observer.Expect('stored after fail', 'B1/10000/A/dA;B2/10000/B/dB;B2/20000/D/dD;');
        Observer.Expect('next', 'No//');
        Observer.Expect('stored', 'B1/10000/A/dA;B2/10000/B/dB;B2/20000/D/dD;');
        Observer.Verify();
    end;

    // A temporary source table: the page opens empty on the new-row line, then Boom fails.
    [Test]
    procedure Temp_EmptyBatch_Boom()
    var
        P: TestPage "LT FUG Temp Worksheet";
        Ok: Boolean;
    begin
        Seed('B3');
        P.OpenEdit();
        Observer.Observe('open', P."Line No.".Value() + '/' + P."No.".Value() + ':' + Log.Take());
        Ok := TryBoomTemp(P);
        Observer.Observe('fail', Format(Ok));
        if not Ok then
            Observer.ObserveError('fail error');
        Observer.Observe('fail log', Log.Take());
        Observer.Observe('after fail', P."Line No.".Value() + '/' + P."No.".Value() + '/' + P.Description.Value() + ':' + Log.Take());
        Observer.Observe('next', Format(P.Next()) + '/' + P."Line No.".Value() + '/' + P."No.".Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('close log', Log.Take());
        Observer.Observe('stored', StoredLines());
        Observer.Expect('open', '0/:N:B3/0 below=Yes;C:B3/0;N:B3/0 below=Yes;C:B3/0');
        Observer.Expect('fail', 'No');
        Observer.Expect('fail error|text', 'Validation error for Field: Boom,  Message = ''LT FUG boom''');
        Observer.Expect('fail error|code', 'TestValidation');
        Observer.Expect('fail log', 'B:start 0;B:error');
        Observer.Expect('after fail', '//:');
        Observer.Expect('next', 'No//:');
        Observer.Expect('close log', '');
        Observer.Expect('stored', 'B1/10000/A/dA;B2/10000/B/dB;B2/20000/D/dD;');
        Observer.Verify();
    end;

    // The page as a part: LT FUG Part in a card host, on the new-row line of the empty batch B3, then Boom fails.
    [Test]
    procedure Part_EmptyBatch_Boom()
    var
        P: TestPage "LT FUG Host";
        Ok: Boolean;
    begin
        Seed('B3');
        P.OpenEdit();
        Observer.Observe('open', P.Lines."Line No.".Value() + '/' + P.Lines."No.".Value() + ':' + Log.Take());
        Ok := TryBoomPart(P);
        Observer.Observe('fail', Format(Ok));
        if not Ok then
            Observer.ObserveError('fail error');
        Observer.Observe('fail log', Log.Take());
        Observer.Observe('after fail', P.Lines."Line No.".Value() + '/' + P.Lines."No.".Value() + '/' + P.Lines.Description.Value() + ':' + Log.Take());
        Observer.Observe('stored after fail', StoredLines());
        Observer.Observe('next', Format(P.Lines.Next()) + '/' + P.Lines."Line No.".Value() + '/' + P.Lines."No.".Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('close log', Log.Take());
        Observer.Observe('stored', StoredLines());
        Observer.Expect('open', '0/:N:B3/0 below=Yes;C:B3/0;N:B3/0 below=Yes;C:B3/0;N:B3/0 below=Yes;C:B3/0');
        Observer.Expect('fail', 'No');
        Observer.Expect('fail error|text', 'Validation error for Field: Boom,  Message = ''LT FUG boom''');
        Observer.Expect('fail error|code', 'TestValidation');
        Observer.Expect('fail log', 'B:start 0;B:error');
        Observer.Expect('after fail', '//:');
        Observer.Expect('stored after fail', 'B1/10000/A/dA;B2/10000/B/dB;B2/20000/D/dD;');
        Observer.Expect('next', 'No//:');
        Observer.Expect('close log', '');
        Observer.Expect('stored', 'B1/10000/A/dA;B2/10000/B/dB;B2/20000/D/dD;');
        Observer.Verify();
    end;
}
