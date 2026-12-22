// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testpage/testpage-last-method
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/triggers-auto/page/devenv-onaftergetrecord-page-trigger
// Scope: in-scope (Cloud). TestPage; ModalPageHandler and PageHandler with a TestPage.
// local object: a repeater column whose source is a function call, and what the column function logs, are what is under test
// Fixtures used: Probe Observer (codeunit 69160); own objects 88322 to 88327
// Probe (al-runner issue 6924, runner PR 10951): TestPage.Last() on a long list page whose repeater has a column with a function as source
//   (field(CalcCol; Calc())) or a column with StyleExpr, Visible and Editable. Calc logs F<id>; the row triggers log R<id> and C<id>; the
//   find page (OnFindRecord/OnNextRecord pass through) logs F(<Which>) and N(<Steps>). Cells: plain page, find page and a page with
//   StyleExpr, Visible and Editable set from variables (a procedure call is not allowed there: AL0322), each at 25 and 41 rows, opened with
//   OpenView or from a Page variable with LookupMode(true) and RunModal; Last() then Previous(); the column value of the TestPage.
// Result (measured, identical on 27.5, 28.5 and 29.0): the column function runs once after OnAfterGetRecord of every row the walk reads
//   (R<k>;F<k>), except for the first R of a sequence (the re-read of the row the cursor is on: R20 at the start of Last(), R1 in the open,
//   R<p> of Previous()), and once more after OnAfterGetCurrRecord of the shown row. Reading the value on the TestPage calls nothing.
//   On the find page F<k> follows R<k> before the N(1) of that row.
// BC versions: 27, 28, 29

table 88322 "WA Row"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; Id; Integer) { DataClassification = SystemMetadata; }
        field(2; Name; Text[30]) { DataClassification = SystemMetadata; }
    }
    keys { key(PK; Id) { Clustered = true; } }
}

codeunit 88323 "WA Log"
{
    SingleInstance = true;
    var
        Text: Text;
        Entries: Integer;

    procedure Add(Entry: Text)
    begin
        if Text <> '' then
            Text += ';';
        Text += Entry;
        Entries += 1;
    end;

    procedure Take() Result: Text
    begin
        Result := Format(Entries) + ':' + Text;
        Text := '';
        Entries := 0;
    end;
}

page 88324 "WA Fn Plain"
{
    PageType = List;
    SourceTable = "WA Row";
    ApplicationArea = All;
    UsageCategory = None;
    Editable = false;
    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(Id; Rec.Id) { ApplicationArea = All; }
                field(CalcCol; Calc()) { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        Log.Add('R' + Format(Rec.Id));
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('C' + Format(Rec.Id));
    end;

    local procedure Calc(): Text
    begin
        Log.Add('F' + Format(Rec.Id));
        exit('v' + Format(Rec.Id));
    end;

    var
        Log: Codeunit "WA Log";
}

page 88325 "WA Fn Find"
{
    PageType = List;
    SourceTable = "WA Row";
    ApplicationArea = All;
    UsageCategory = None;
    Editable = false;
    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(Id; Rec.Id) { ApplicationArea = All; }
                field(CalcCol; Calc()) { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
            }
        }
    }

    trigger OnFindRecord(Which: Text): Boolean
    var
        Found: Boolean;
    begin
        Found := Rec.Find(Which);
        Log.Add('F(' + Which + ')=' + Format(Found));
        exit(Found);
    end;

    trigger OnNextRecord(Steps: Integer): Integer
    var
        Moved: Integer;
    begin
        Moved := Rec.Next(Steps);
        Log.Add('N(' + Format(Steps) + ')=' + Format(Moved));
        exit(Moved);
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Add('R' + Format(Rec.Id));
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('C' + Format(Rec.Id));
    end;

    local procedure Calc(): Text
    begin
        Log.Add('F' + Format(Rec.Id));
        exit('v' + Format(Rec.Id));
    end;

    var
        Log: Codeunit "WA Log";
}

page 88326 "WA Fn Style"
{
    PageType = List;
    SourceTable = "WA Row";
    ApplicationArea = All;
    UsageCategory = None;
    Editable = false;
    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(Id; Rec.Id) { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; StyleExpr = StyleTxt; Visible = VisFlag; Editable = EdFlag; }
            }
        }
    }

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('C' + Format(Rec.Id));
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Add('R' + Format(Rec.Id));
        SetFlags();
    end;

    local procedure SetFlags()
    begin
        Log.Add('S' + Format(Rec.Id));
        StyleTxt := 'Standard';
        VisFlag := Rec.Id <> 3;
        EdFlag := Rec.Id mod 2 = 0;
    end;

    var
        StyleTxt: Text;
        VisFlag: Boolean;
        EdFlag: Boolean;

    var
        Log: Codeunit "WA Log";
}

codeunit 88327 "WA T1 Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "WA Log";

    local procedure Initialize(Count: Integer)
    var
        Row: Record "WA Row";
        i: Integer;
    begin
        Observer.Discard();
        Row.DeleteAll();
        Log.Take();
        for i := 1 to Count do begin
            Row.Init();
            Row.Id := i;
            Row.Name := 'N' + Format(i);
            Row.Insert();
        end;
    end;

    [Test]
    procedure Fn_Plain_OpenView_25()
    // CLAIM: 25 rows: OpenView() reads 45 entries; Last() Yes, row 25, 15 log entries; val v25; Previous() Yes, row 24, 5 log entries; valPrev v24
    var
        P: TestPage "WA Fn Plain";
    begin
        Initialize(25);
        P.OpenView();
        Observer.Observe('open', Log.Take());
        Observer.Observe('last', Format(P.Last()));
        Observer.Observe('shown', P.Id.Value());
        Observer.Observe('log', Log.Take());
        Observer.Observe('val', P.CalcCol.Value());
        Observer.Observe('logVal', Log.Take());
        Observer.Observe('prev', Format(P.Previous()));
        Observer.Observe('shownPrev', P.Id.Value());
        Observer.Observe('logPrev', Log.Take());
        Observer.Observe('valPrev', P.CalcCol.Value());
        Observer.Observe('logValPrev', Log.Take());
        P.Close();
        Observer.Expect('open', '45:R1;F1;R2;F2;R3;F3;R4;F4;R5;F5;R6;F6;R7;F7;R8;F8;R9;F9;R10;F10;R11;F11;R12;F12;R13;F13;R14;F14;R15;F15;R16;F16;R17;F17;R18;F18;R19;F19;R20;F20;R1;R1;F1;C1;F1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('shown', '25');
        Observer.Expect('log', '15:R20;R21;F21;R22;F22;R23;F23;R24;F24;R25;F25;R25;F25;C25;F25');
        Observer.Expect('val', 'v25');
        Observer.Expect('logVal', '0:');
        Observer.Expect('prev', 'Yes');
        Observer.Expect('shownPrev', '24');
        Observer.Expect('logPrev', '5:R24;R24;F24;C24;F24');
        Observer.Expect('valPrev', 'v24');
        Observer.Expect('logValPrev', '0:');
        Observer.Verify();
    end;

    [Test]
    procedure Fn_Plain_OpenView_41()
    // CLAIM: 41 rows: OpenView() reads 45 entries; Last() Yes, row 41, 47 log entries; val v41; Previous() Yes, row 40, 5 log entries; valPrev v40
    var
        P: TestPage "WA Fn Plain";
    begin
        Initialize(41);
        P.OpenView();
        Observer.Observe('open', Log.Take());
        Observer.Observe('last', Format(P.Last()));
        Observer.Observe('shown', P.Id.Value());
        Observer.Observe('log', Log.Take());
        Observer.Observe('val', P.CalcCol.Value());
        Observer.Observe('logVal', Log.Take());
        Observer.Observe('prev', Format(P.Previous()));
        Observer.Observe('shownPrev', P.Id.Value());
        Observer.Observe('logPrev', Log.Take());
        Observer.Observe('valPrev', P.CalcCol.Value());
        Observer.Observe('logValPrev', Log.Take());
        P.Close();
        Observer.Expect('open', '45:R1;F1;R2;F2;R3;F3;R4;F4;R5;F5;R6;F6;R7;F7;R8;F8;R9;F9;R10;F10;R11;F11;R12;F12;R13;F13;R14;F14;R15;F15;R16;F16;R17;F17;R18;F18;R19;F19;R20;F20;R1;R1;F1;C1;F1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('shown', '41');
        Observer.Expect('log', '47:R20;R21;F21;R22;F22;R23;F23;R24;F24;R25;F25;R26;F26;R27;F27;R28;F28;R29;F29;R30;F30;R31;F31;R32;F32;R33;F33;R34;F34;R35;F35;R36;F36;R37;F37;R38;F38;R39;F39;R40;F40;R41;F41;R41;F41;C41;F41');
        Observer.Expect('val', 'v41');
        Observer.Expect('logVal', '0:');
        Observer.Expect('prev', 'Yes');
        Observer.Expect('shownPrev', '40');
        Observer.Expect('logPrev', '5:R40;R40;F40;C40;F40');
        Observer.Expect('valPrev', 'v40');
        Observer.Expect('logValPrev', '0:');
        Observer.Verify();
    end;

    [Test]
    procedure Fn_Find_OpenView_25()
    // CLAIM: 25 rows: OpenView() reads 67 entries; Last() Yes, row 25, 22 log entries; val v25; Previous() Yes, row 24, 6 log entries; valPrev v24
    var
        P: TestPage "WA Fn Find";
    begin
        Initialize(25);
        P.OpenView();
        Observer.Observe('open', Log.Take());
        Observer.Observe('last', Format(P.Last()));
        Observer.Observe('shown', P.Id.Value());
        Observer.Observe('log', Log.Take());
        Observer.Observe('val', P.CalcCol.Value());
        Observer.Observe('logVal', Log.Take());
        Observer.Observe('prev', Format(P.Previous()));
        Observer.Observe('shownPrev', P.Id.Value());
        Observer.Observe('logPrev', Log.Take());
        Observer.Observe('valPrev', P.CalcCol.Value());
        Observer.Observe('logValPrev', Log.Take());
        P.Close();
        Observer.Expect('open', '67:F(=><)=Yes;R1;F1;N(1)=1;R2;F2;N(1)=1;R3;F3;N(1)=1;R4;F4;N(1)=1;R5;F5;N(1)=1;R6;F6;N(1)=1;R7;F7;N(1)=1;R8;F8;N(1)=1;R9;F9;N(1)=1;R10;F10;N(1)=1;R11;F11;N(1)=1;R12;F12;N(1)=1;R13;F13;N(1)=1;R14;F14;N(1)=1;R15;F15;N(1)=1;R16;F16;N(1)=1;R17;F17;N(1)=1;R18;F18;N(1)=1;R19;F19;N(1)=1;R20;F20;R1;N(-1)=0;F(=)=Yes;R1;F1;C1;F1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('shown', '25');
        Observer.Expect('log', '22:R20;N(1)=1;R21;F21;N(1)=1;R22;F22;N(1)=1;R23;F23;N(1)=1;R24;F24;N(1)=1;R25;F25;N(1)=0;F(=)=Yes;R25;F25;C25;F25');
        Observer.Expect('val', 'v25');
        Observer.Expect('logVal', '0:');
        Observer.Expect('prev', 'Yes');
        Observer.Expect('shownPrev', '24');
        Observer.Expect('logPrev', '6:R24;F(=)=Yes;R24;F24;C24;F24');
        Observer.Expect('valPrev', 'v24');
        Observer.Expect('logValPrev', '0:');
        Observer.Verify();
    end;

    [Test]
    procedure Fn_Find_OpenView_41()
    // CLAIM: 41 rows: OpenView() reads 67 entries; Last() Yes, row 41, 70 log entries; val v41; Previous() Yes, row 40, 6 log entries; valPrev v40
    var
        P: TestPage "WA Fn Find";
    begin
        Initialize(41);
        P.OpenView();
        Observer.Observe('open', Log.Take());
        Observer.Observe('last', Format(P.Last()));
        Observer.Observe('shown', P.Id.Value());
        Observer.Observe('log', Log.Take());
        Observer.Observe('val', P.CalcCol.Value());
        Observer.Observe('logVal', Log.Take());
        Observer.Observe('prev', Format(P.Previous()));
        Observer.Observe('shownPrev', P.Id.Value());
        Observer.Observe('logPrev', Log.Take());
        Observer.Observe('valPrev', P.CalcCol.Value());
        Observer.Observe('logValPrev', Log.Take());
        P.Close();
        Observer.Expect('open', '67:F(=><)=Yes;R1;F1;N(1)=1;R2;F2;N(1)=1;R3;F3;N(1)=1;R4;F4;N(1)=1;R5;F5;N(1)=1;R6;F6;N(1)=1;R7;F7;N(1)=1;R8;F8;N(1)=1;R9;F9;N(1)=1;R10;F10;N(1)=1;R11;F11;N(1)=1;R12;F12;N(1)=1;R13;F13;N(1)=1;R14;F14;N(1)=1;R15;F15;N(1)=1;R16;F16;N(1)=1;R17;F17;N(1)=1;R18;F18;N(1)=1;R19;F19;N(1)=1;R20;F20;R1;N(-1)=0;F(=)=Yes;R1;F1;C1;F1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('shown', '41');
        Observer.Expect('log', '70:R20;N(1)=1;R21;F21;N(1)=1;R22;F22;N(1)=1;R23;F23;N(1)=1;R24;F24;N(1)=1;R25;F25;N(1)=1;R26;F26;N(1)=1;R27;F27;N(1)=1;R28;F28;N(1)=1;R29;F29;N(1)=1;R30;F30;N(1)=1;R31;F31;N(1)=1;R32;F32;N(1)=1;R33;F33;N(1)=1;R34;F34;N(1)=1;R35;F35;N(1)=1;R36;F36;N(1)=1;R37;F37;N(1)=1;R38;F38;N(1)=1;R39;F39;N(1)=1;R40;F40;N(1)=1;R41;F41;N(1)=0;F(=)=Yes;R41;F41;C41;F41');
        Observer.Expect('val', 'v41');
        Observer.Expect('logVal', '0:');
        Observer.Expect('prev', 'Yes');
        Observer.Expect('shownPrev', '40');
        Observer.Expect('logPrev', '6:R40;F(=)=Yes;R40;F40;C40;F40');
        Observer.Expect('valPrev', 'v40');
        Observer.Expect('logValPrev', '0:');
        Observer.Verify();
    end;

    [Test]
    procedure Fn_Style_OpenView_25()
    // CLAIM: 25 rows: OpenView() reads 59 entries; Last() Yes, row 25, 5 log entries; val N25 vis=Yes ed=No; Previous() Yes, row 24, 5 log entries; valPrev N24 vis=Yes ed=No
    var
        P: TestPage "WA Fn Style";
    begin
        Initialize(25);
        P.OpenView();
        Observer.Observe('open', Log.Take());
        Observer.Observe('last', Format(P.Last()));
        Observer.Observe('shown', P.Id.Value());
        Observer.Observe('log', Log.Take());
        Observer.Observe('val', P.Name.Value() + ' vis=' + Format(P.Name.Visible()) + ' ed=' + Format(P.Name.Editable()));
        Observer.Observe('logVal', Log.Take());
        Observer.Observe('prev', Format(P.Previous()));
        Observer.Observe('shownPrev', P.Id.Value());
        Observer.Observe('logPrev', Log.Take());
        Observer.Observe('valPrev', P.Name.Value() + ' vis=' + Format(P.Name.Visible()) + ' ed=' + Format(P.Name.Editable()));
        Observer.Observe('logValPrev', Log.Take());
        P.Close();
        Observer.Expect('open', '59:R1;S1;R2;S2;R3;S3;R4;S4;R5;S5;R6;S6;R7;S7;R8;S8;R9;S9;R10;S10;R11;S11;R12;S12;R13;S13;R14;S14;R15;S15;R16;S16;R17;S17;R18;S18;R19;S19;R20;S20;R1;S1;R20;S20;R21;S21;R22;S22;R23;S23;R24;S24;R25;S25;R1;S1;R1;S1;C1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('shown', '25');
        Observer.Expect('log', '5:R25;S25;R25;S25;C25');
        Observer.Expect('val', 'N25 vis=Yes ed=No');
        Observer.Expect('logVal', '0:');
        Observer.Expect('prev', 'Yes');
        Observer.Expect('shownPrev', '24');
        Observer.Expect('logPrev', '5:R24;S24;R24;S24;C24');
        Observer.Expect('valPrev', 'N24 vis=Yes ed=No');
        Observer.Expect('logValPrev', '0:');
        Observer.Verify();
    end;

    [Test]
    procedure Fn_Style_OpenView_41()
    // CLAIM: 41 rows: OpenView() reads 89 entries; Last() Yes, row 41, 7 log entries; val N41 vis=Yes ed=No; Previous() Yes, row 40, 5 log entries; valPrev N40 vis=Yes ed=No
    var
        P: TestPage "WA Fn Style";
    begin
        Initialize(41);
        P.OpenView();
        Observer.Observe('open', Log.Take());
        Observer.Observe('last', Format(P.Last()));
        Observer.Observe('shown', P.Id.Value());
        Observer.Observe('log', Log.Take());
        Observer.Observe('val', P.Name.Value() + ' vis=' + Format(P.Name.Visible()) + ' ed=' + Format(P.Name.Editable()));
        Observer.Observe('logVal', Log.Take());
        Observer.Observe('prev', Format(P.Previous()));
        Observer.Observe('shownPrev', P.Id.Value());
        Observer.Observe('logPrev', Log.Take());
        Observer.Observe('valPrev', P.Name.Value() + ' vis=' + Format(P.Name.Visible()) + ' ed=' + Format(P.Name.Editable()));
        Observer.Observe('logValPrev', Log.Take());
        P.Close();
        Observer.Expect('open', '89:R1;S1;R2;S2;R3;S3;R4;S4;R5;S5;R6;S6;R7;S7;R8;S8;R9;S9;R10;S10;R11;S11;R12;S12;R13;S13;R14;S14;R15;S15;R16;S16;R17;S17;R18;S18;R19;S19;R20;S20;R1;S1;R20;S20;R21;S21;R22;S22;R23;S23;R24;S24;R25;S25;R26;S26;R27;S27;R28;S28;R29;S29;R30;S30;R31;S31;R32;S32;R33;S33;R34;S34;R35;S35;R36;S36;R37;S37;R38;S38;R39;S39;R40;S40;R1;S1;R1;S1;C1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('shown', '41');
        Observer.Expect('log', '7:R40;S40;R41;S41;R41;S41;C41');
        Observer.Expect('val', 'N41 vis=Yes ed=No');
        Observer.Expect('logVal', '0:');
        Observer.Expect('prev', 'Yes');
        Observer.Expect('shownPrev', '40');
        Observer.Expect('logPrev', '5:R40;S40;R40;S40;C40');
        Observer.Expect('valPrev', 'N40 vis=Yes ed=No');
        Observer.Expect('logValPrev', '0:');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HandlePlain')]
    procedure Fn_Plain_LookupVar_25()
    // CLAIM: 25 rows: open: 45 log entries; Last() Yes, row 25, 15 log entries; val v25; Previous() Yes, row 24, 5 log entries; valPrev v24; RunModal returns LookupOK with row 25 current at the close; OK 0 log entries; after the close 0 log entries
    var
        List: Page "WA Fn Plain";
        Action: Action;
    begin
        Initialize(25);
        List.LookupMode(true);
        Action := List.RunModal();
        Observer.Observe('action', Format(Action));
        Observer.Observe('logAfter', Log.Take());
        Observer.Expect('open', '45:R1;F1;R2;F2;R3;F3;R4;F4;R5;F5;R6;F6;R7;F7;R8;F8;R9;F9;R10;F10;R11;F11;R12;F12;R13;F13;R14;F14;R15;F15;R16;F16;R17;F17;R18;F18;R19;F19;R20;F20;R1;R1;F1;C1;F1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('shown', '25');
        Observer.Expect('log', '15:R20;R21;F21;R22;F22;R23;F23;R24;F24;R25;F25;R25;F25;C25;F25');
        Observer.Expect('val', 'v25');
        Observer.Expect('logVal', '0:');
        Observer.Expect('prev', 'Yes');
        Observer.Expect('logPrev', '5:R24;R24;F24;C24;F24');
        Observer.Expect('valPrev', 'v24');
        Observer.Expect('logValPrev', '0:');
        Observer.Expect('logOk', '0:');
        Observer.Expect('action', 'LookupOK');
        Observer.Expect('logAfter', '0:');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HandlePlain')]
    procedure Fn_Plain_LookupVar_41()
    // CLAIM: 41 rows: open: 45 log entries; Last() Yes, row 41, 47 log entries; val v41; Previous() Yes, row 40, 5 log entries; valPrev v40; RunModal returns LookupOK with row 41 current at the close; OK 0 log entries; after the close 0 log entries
    var
        List: Page "WA Fn Plain";
        Action: Action;
    begin
        Initialize(41);
        List.LookupMode(true);
        Action := List.RunModal();
        Observer.Observe('action', Format(Action));
        Observer.Observe('logAfter', Log.Take());
        Observer.Expect('open', '45:R1;F1;R2;F2;R3;F3;R4;F4;R5;F5;R6;F6;R7;F7;R8;F8;R9;F9;R10;F10;R11;F11;R12;F12;R13;F13;R14;F14;R15;F15;R16;F16;R17;F17;R18;F18;R19;F19;R20;F20;R1;R1;F1;C1;F1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('shown', '41');
        Observer.Expect('log', '47:R20;R21;F21;R22;F22;R23;F23;R24;F24;R25;F25;R26;F26;R27;F27;R28;F28;R29;F29;R30;F30;R31;F31;R32;F32;R33;F33;R34;F34;R35;F35;R36;F36;R37;F37;R38;F38;R39;F39;R40;F40;R41;F41;R41;F41;C41;F41');
        Observer.Expect('val', 'v41');
        Observer.Expect('logVal', '0:');
        Observer.Expect('prev', 'Yes');
        Observer.Expect('logPrev', '5:R40;R40;F40;C40;F40');
        Observer.Expect('valPrev', 'v40');
        Observer.Expect('logValPrev', '0:');
        Observer.Expect('logOk', '0:');
        Observer.Expect('action', 'LookupOK');
        Observer.Expect('logAfter', '0:');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HandleStyle')]
    procedure Fn_Style_LookupVar_25()
    // CLAIM: 25 rows: open: 59 log entries; Last() Yes, row 25, 5 log entries; val N25 vis=Yes ed=No; Previous() Yes, row 24, 5 log entries; valPrev N24 vis=Yes ed=No; RunModal returns LookupOK with row 25 current at the close; OK 0 log entries; after the close 0 log entries
    var
        List: Page "WA Fn Style";
        Action: Action;
    begin
        Initialize(25);
        List.LookupMode(true);
        Action := List.RunModal();
        Observer.Observe('action', Format(Action));
        Observer.Observe('logAfter', Log.Take());
        Observer.Expect('open', '59:R1;S1;R2;S2;R3;S3;R4;S4;R5;S5;R6;S6;R7;S7;R8;S8;R9;S9;R10;S10;R11;S11;R12;S12;R13;S13;R14;S14;R15;S15;R16;S16;R17;S17;R18;S18;R19;S19;R20;S20;R1;S1;R20;S20;R21;S21;R22;S22;R23;S23;R24;S24;R25;S25;R1;S1;R1;S1;C1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('shown', '25');
        Observer.Expect('log', '5:R25;S25;R25;S25;C25');
        Observer.Expect('val', 'N25 vis=Yes ed=No');
        Observer.Expect('logVal', '0:');
        Observer.Expect('prev', 'Yes');
        Observer.Expect('logPrev', '5:R24;S24;R24;S24;C24');
        Observer.Expect('valPrev', 'N24 vis=Yes ed=No');
        Observer.Expect('logValPrev', '0:');
        Observer.Expect('logOk', '0:');
        Observer.Expect('action', 'LookupOK');
        Observer.Expect('logAfter', '0:');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HandleStyle')]
    procedure Fn_Style_LookupVar_41()
    // CLAIM: 41 rows: open: 89 log entries; Last() Yes, row 41, 7 log entries; val N41 vis=Yes ed=No; Previous() Yes, row 40, 5 log entries; valPrev N40 vis=Yes ed=No; RunModal returns LookupOK with row 41 current at the close; OK 0 log entries; after the close 0 log entries
    var
        List: Page "WA Fn Style";
        Action: Action;
    begin
        Initialize(41);
        List.LookupMode(true);
        Action := List.RunModal();
        Observer.Observe('action', Format(Action));
        Observer.Observe('logAfter', Log.Take());
        Observer.Expect('open', '89:R1;S1;R2;S2;R3;S3;R4;S4;R5;S5;R6;S6;R7;S7;R8;S8;R9;S9;R10;S10;R11;S11;R12;S12;R13;S13;R14;S14;R15;S15;R16;S16;R17;S17;R18;S18;R19;S19;R20;S20;R1;S1;R20;S20;R21;S21;R22;S22;R23;S23;R24;S24;R25;S25;R26;S26;R27;S27;R28;S28;R29;S29;R30;S30;R31;S31;R32;S32;R33;S33;R34;S34;R35;S35;R36;S36;R37;S37;R38;S38;R39;S39;R40;S40;R1;S1;R1;S1;C1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('shown', '41');
        Observer.Expect('log', '7:R40;S40;R41;S41;R41;S41;C41');
        Observer.Expect('val', 'N41 vis=Yes ed=No');
        Observer.Expect('logVal', '0:');
        Observer.Expect('prev', 'Yes');
        Observer.Expect('logPrev', '5:R40;S40;R40;S40;C40');
        Observer.Expect('valPrev', 'N40 vis=Yes ed=No');
        Observer.Expect('logValPrev', '0:');
        Observer.Expect('logOk', '0:');
        Observer.Expect('action', 'LookupOK');
        Observer.Expect('logAfter', '0:');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure HandlePlain(var P: TestPage "WA Fn Plain")
    begin
        Observer.Observe('open', Log.Take());
        Observer.Observe('last', Format(P.Last()));
        Observer.Observe('shown', P.Id.Value());
        Observer.Observe('log', Log.Take());
        Observer.Observe('val', P.CalcCol.Value());
        Observer.Observe('logVal', Log.Take());
        Observer.Observe('prev', Format(P.Previous()));
        Observer.Observe('logPrev', Log.Take());
        Observer.Observe('valPrev', P.CalcCol.Value());
        Observer.Observe('logValPrev', Log.Take());
        P.OK().Invoke();
        Observer.Observe('logOk', Log.Take());
    end;

    [ModalPageHandler]
    procedure HandleStyle(var P: TestPage "WA Fn Style")
    begin
        Observer.Observe('open', Log.Take());
        Observer.Observe('last', Format(P.Last()));
        Observer.Observe('shown', P.Id.Value());
        Observer.Observe('log', Log.Take());
        Observer.Observe('val', P.Name.Value() + ' vis=' + Format(P.Name.Visible()) + ' ed=' + Format(P.Name.Editable()));
        Observer.Observe('logVal', Log.Take());
        Observer.Observe('prev', Format(P.Previous()));
        Observer.Observe('logPrev', Log.Take());
        Observer.Observe('valPrev', P.Name.Value() + ' vis=' + Format(P.Name.Visible()) + ' ed=' + Format(P.Name.Editable()));
        Observer.Observe('logValPrev', Log.Take());
        P.OK().Invoke();
        Observer.Observe('logOk', Log.Take());
    end;
}
