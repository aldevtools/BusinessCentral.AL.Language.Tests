// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testpage/testpage-last-method
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/triggers-auto/page/devenv-onfindrecord-page-trigger
// Scope: in-scope (Cloud). TestPage; ModalPageHandler with a TestPage.
// local object: the page triggers OnFindRecord and OnNextRecord and the row count are what is under test
// Fixtures used: Probe Observer (codeunit 69160); own table 63990, log codeunit 63991, pages 63992 and 63993, test codeunit 63994
// Probe (al-runner issue 6924, a partner suite): base page "Item List" declares OnFindRecord and OnNextRecord that pass through to
//   Rec.Find(Which) and Rec.Next(Steps). LastOnLongListCode.al measures Last() past the first window of 20 rows on pages without these
//   two triggers; PnF06FindListMoves.al measures a page with them at 25 rows. This file measures a page with them at 20, 21, 25, 39,
//   40, 41, 60, 61 and 100 rows.
// Area: TestPage.Last() on a list page with OnFindRecord and OnNextRecord. Pages: Traced (63992: the two triggers log F(<Which>)=<found>
//   and N(<Steps>)=<moved> and pass through; OnAfterGetRecord R<id> and OnAfterGetCurrRecord C<id> log too) and Plain (63993: the two
//   triggers pass through and log nothing). Opened with TestPage.OpenView, or from a Page variable with LookupMode(true) and RunModal
//   whose ModalPageHandler calls Last() and OK (the lookup cells also read the action, GetRecord and CurrPage.SetSelectionFilter on the
//   closed variable). Each cell reads the log of the open, the result of Last(), the row shown and the log of Last().
//   Log entries are separated by ";", the number of entries is in front.
// Result (measured, identical on 27.5, 28.5 and 29.0): see the Expect lines. Last() is one walk to the end of the view, whatever the
//   row count: OnNextRecord(1) is asked after every row from row 20 on, the ask after the last row moves 0, then OnFindRecord('=') and
//   OnAfterGetRecord run for the last row once more and OnAfterGetCurrRecord for it once. No row repeats and nothing pauses at 40 or 60.
//   The Plain page reads the same rows. Closing with OK runs no trigger; GetRecord and CurrPage.SetSelectionFilter give the last row.
// Not measured: a cursor that is not on the first row, a filtered or descending view, a second key, a temporary source, a part.
// BC versions: 27, 28, 29

table 63990 "PNL FP Row"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; Id; Integer) { DataClassification = SystemMetadata; }
        field(2; Name; Text[30]) { DataClassification = SystemMetadata; }
    }
    keys { key(PK; Id) { Clustered = true; } }
}

codeunit 63991 "PNL FP Log"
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

page 63992 "PNL FP Traced"
{
    PageType = List;
    SourceTable = "PNL FP Row";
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

    procedure SetSelection(var Row: Record "PNL FP Row")
    begin
        CurrPage.SetSelectionFilter(Row);
    end;

    var
        Log: Codeunit "PNL FP Log";
}

page 63993 "PNL FP Plain"
{
    PageType = List;
    SourceTable = "PNL FP Row";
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
                field(Name; Rec.Name) { ApplicationArea = All; }
            }
        }
    }

    trigger OnFindRecord(Which: Text): Boolean
    begin
        exit(Rec.Find(Which));
    end;

    trigger OnNextRecord(Steps: Integer): Integer
    begin
        exit(Rec.Next(Steps));
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Add('R' + Format(Rec.Id));
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('C' + Format(Rec.Id));
    end;

    procedure SetSelection(var Row: Record "PNL FP Row")
    begin
        CurrPage.SetSelectionFilter(Row);
    end;

    var
        Log: Codeunit "PNL FP Log";
}

codeunit 63994 "PNL FP Last"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "PNL FP Log";

    local procedure Initialize(Count: Integer)
    var
        Row: Record "PNL FP Row";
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
    procedure Traced_OpenView_20Rows_Last()
    // CLAIM: on the traced page (its OnFindRecord and OnNextRecord log and pass through) opened with OpenView over 20 rows, Last() reads from row 20 to row 20 in one walk, then the last row once more with its OnAfterGetCurrRecord.
    var
        P: TestPage "PNL FP Traced";
    begin
        Initialize(20);
        P.OpenView();
        Observer.Observe('open', Log.Take());
        Observer.Observe('last', Format(P.Last()));
        Observer.Observe('shown', P.Id.Value());
        Observer.Observe('log', Log.Take());
        P.Close();
        Observer.Expect('open', '45:F(=><)=Yes;R1;N(1)=1;R2;N(1)=1;R3;N(1)=1;R4;N(1)=1;R5;N(1)=1;R6;N(1)=1;R7;N(1)=1;R8;N(1)=1;R9;N(1)=1;R10;N(1)=1;R11;N(1)=1;R12;N(1)=1;R13;N(1)=1;R14;N(1)=1;R15;N(1)=1;R16;N(1)=1;R17;N(1)=1;R18;N(1)=1;R19;N(1)=1;R20;R1;N(-1)=0;F(=)=Yes;R1;C1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('shown', '20');
        Observer.Expect('log', '6:R20;N(1)=0;R20;F(=)=Yes;R20;C20');
        Observer.Verify();
    end;

    [Test]
    procedure Traced_OpenView_21Rows_Last()
    // CLAIM: on the traced page (its OnFindRecord and OnNextRecord log and pass through) opened with OpenView over 21 rows, Last() reads from row 20 to row 21 in one walk, then the last row once more with its OnAfterGetCurrRecord.
    var
        P: TestPage "PNL FP Traced";
    begin
        Initialize(21);
        P.OpenView();
        Observer.Observe('open', Log.Take());
        Observer.Observe('last', Format(P.Last()));
        Observer.Observe('shown', P.Id.Value());
        Observer.Observe('log', Log.Take());
        P.Close();
        Observer.Expect('open', '45:F(=><)=Yes;R1;N(1)=1;R2;N(1)=1;R3;N(1)=1;R4;N(1)=1;R5;N(1)=1;R6;N(1)=1;R7;N(1)=1;R8;N(1)=1;R9;N(1)=1;R10;N(1)=1;R11;N(1)=1;R12;N(1)=1;R13;N(1)=1;R14;N(1)=1;R15;N(1)=1;R16;N(1)=1;R17;N(1)=1;R18;N(1)=1;R19;N(1)=1;R20;R1;N(-1)=0;F(=)=Yes;R1;C1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('shown', '21');
        Observer.Expect('log', '7:R20;N(1)=1;R21;N(1)=0;F(=)=Yes;R21;C21');
        Observer.Verify();
    end;

    [Test]
    procedure Traced_OpenView_25Rows_Last()
    // CLAIM: on the traced page (its OnFindRecord and OnNextRecord log and pass through) opened with OpenView over 25 rows, Last() reads from row 20 to row 25 in one walk, then the last row once more with its OnAfterGetCurrRecord.
    var
        P: TestPage "PNL FP Traced";
    begin
        Initialize(25);
        P.OpenView();
        Observer.Observe('open', Log.Take());
        Observer.Observe('last', Format(P.Last()));
        Observer.Observe('shown', P.Id.Value());
        Observer.Observe('log', Log.Take());
        P.Close();
        Observer.Expect('open', '45:F(=><)=Yes;R1;N(1)=1;R2;N(1)=1;R3;N(1)=1;R4;N(1)=1;R5;N(1)=1;R6;N(1)=1;R7;N(1)=1;R8;N(1)=1;R9;N(1)=1;R10;N(1)=1;R11;N(1)=1;R12;N(1)=1;R13;N(1)=1;R14;N(1)=1;R15;N(1)=1;R16;N(1)=1;R17;N(1)=1;R18;N(1)=1;R19;N(1)=1;R20;R1;N(-1)=0;F(=)=Yes;R1;C1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('shown', '25');
        Observer.Expect('log', '15:R20;N(1)=1;R21;N(1)=1;R22;N(1)=1;R23;N(1)=1;R24;N(1)=1;R25;N(1)=0;F(=)=Yes;R25;C25');
        Observer.Verify();
    end;

    [Test]
    procedure Traced_OpenView_39Rows_Last()
    // CLAIM: on the traced page (its OnFindRecord and OnNextRecord log and pass through) opened with OpenView over 39 rows, Last() reads from row 20 to row 39 in one walk, then the last row once more with its OnAfterGetCurrRecord.
    var
        P: TestPage "PNL FP Traced";
    begin
        Initialize(39);
        P.OpenView();
        Observer.Observe('open', Log.Take());
        Observer.Observe('last', Format(P.Last()));
        Observer.Observe('shown', P.Id.Value());
        Observer.Observe('log', Log.Take());
        P.Close();
        Observer.Expect('open', '45:F(=><)=Yes;R1;N(1)=1;R2;N(1)=1;R3;N(1)=1;R4;N(1)=1;R5;N(1)=1;R6;N(1)=1;R7;N(1)=1;R8;N(1)=1;R9;N(1)=1;R10;N(1)=1;R11;N(1)=1;R12;N(1)=1;R13;N(1)=1;R14;N(1)=1;R15;N(1)=1;R16;N(1)=1;R17;N(1)=1;R18;N(1)=1;R19;N(1)=1;R20;R1;N(-1)=0;F(=)=Yes;R1;C1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('shown', '39');
        Observer.Expect('log', '43:R20;N(1)=1;R21;N(1)=1;R22;N(1)=1;R23;N(1)=1;R24;N(1)=1;R25;N(1)=1;R26;N(1)=1;R27;N(1)=1;R28;N(1)=1;R29;N(1)=1;R30;N(1)=1;R31;N(1)=1;R32;N(1)=1;R33;N(1)=1;R34;N(1)=1;R35;N(1)=1;R36;N(1)=1;R37;N(1)=1;R38;N(1)=1;R39;N(1)=0;F(=)=Yes;R39;C39');
        Observer.Verify();
    end;

    [Test]
    procedure Traced_OpenView_40Rows_Last()
    // CLAIM: on the traced page (its OnFindRecord and OnNextRecord log and pass through) opened with OpenView over 40 rows, Last() reads from row 20 to row 40 in one walk, then the last row once more with its OnAfterGetCurrRecord.
    var
        P: TestPage "PNL FP Traced";
    begin
        Initialize(40);
        P.OpenView();
        Observer.Observe('open', Log.Take());
        Observer.Observe('last', Format(P.Last()));
        Observer.Observe('shown', P.Id.Value());
        Observer.Observe('log', Log.Take());
        P.Close();
        Observer.Expect('open', '45:F(=><)=Yes;R1;N(1)=1;R2;N(1)=1;R3;N(1)=1;R4;N(1)=1;R5;N(1)=1;R6;N(1)=1;R7;N(1)=1;R8;N(1)=1;R9;N(1)=1;R10;N(1)=1;R11;N(1)=1;R12;N(1)=1;R13;N(1)=1;R14;N(1)=1;R15;N(1)=1;R16;N(1)=1;R17;N(1)=1;R18;N(1)=1;R19;N(1)=1;R20;R1;N(-1)=0;F(=)=Yes;R1;C1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('shown', '40');
        Observer.Expect('log', '45:R20;N(1)=1;R21;N(1)=1;R22;N(1)=1;R23;N(1)=1;R24;N(1)=1;R25;N(1)=1;R26;N(1)=1;R27;N(1)=1;R28;N(1)=1;R29;N(1)=1;R30;N(1)=1;R31;N(1)=1;R32;N(1)=1;R33;N(1)=1;R34;N(1)=1;R35;N(1)=1;R36;N(1)=1;R37;N(1)=1;R38;N(1)=1;R39;N(1)=1;R40;N(1)=0;F(=)=Yes;R40;C40');
        Observer.Verify();
    end;

    [Test]
    procedure Traced_OpenView_41Rows_Last()
    // CLAIM: on the traced page (its OnFindRecord and OnNextRecord log and pass through) opened with OpenView over 41 rows, Last() reads from row 20 to row 41 in one walk, then the last row once more with its OnAfterGetCurrRecord.
    var
        P: TestPage "PNL FP Traced";
    begin
        Initialize(41);
        P.OpenView();
        Observer.Observe('open', Log.Take());
        Observer.Observe('last', Format(P.Last()));
        Observer.Observe('shown', P.Id.Value());
        Observer.Observe('log', Log.Take());
        P.Close();
        Observer.Expect('open', '45:F(=><)=Yes;R1;N(1)=1;R2;N(1)=1;R3;N(1)=1;R4;N(1)=1;R5;N(1)=1;R6;N(1)=1;R7;N(1)=1;R8;N(1)=1;R9;N(1)=1;R10;N(1)=1;R11;N(1)=1;R12;N(1)=1;R13;N(1)=1;R14;N(1)=1;R15;N(1)=1;R16;N(1)=1;R17;N(1)=1;R18;N(1)=1;R19;N(1)=1;R20;R1;N(-1)=0;F(=)=Yes;R1;C1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('shown', '41');
        Observer.Expect('log', '47:R20;N(1)=1;R21;N(1)=1;R22;N(1)=1;R23;N(1)=1;R24;N(1)=1;R25;N(1)=1;R26;N(1)=1;R27;N(1)=1;R28;N(1)=1;R29;N(1)=1;R30;N(1)=1;R31;N(1)=1;R32;N(1)=1;R33;N(1)=1;R34;N(1)=1;R35;N(1)=1;R36;N(1)=1;R37;N(1)=1;R38;N(1)=1;R39;N(1)=1;R40;N(1)=1;R41;N(1)=0;F(=)=Yes;R41;C41');
        Observer.Verify();
    end;

    [Test]
    procedure Traced_OpenView_60Rows_Last()
    // CLAIM: on the traced page (its OnFindRecord and OnNextRecord log and pass through) opened with OpenView over 60 rows, Last() reads from row 20 to row 60 in one walk, then the last row once more with its OnAfterGetCurrRecord.
    var
        P: TestPage "PNL FP Traced";
    begin
        Initialize(60);
        P.OpenView();
        Observer.Observe('open', Log.Take());
        Observer.Observe('last', Format(P.Last()));
        Observer.Observe('shown', P.Id.Value());
        Observer.Observe('log', Log.Take());
        P.Close();
        Observer.Expect('open', '45:F(=><)=Yes;R1;N(1)=1;R2;N(1)=1;R3;N(1)=1;R4;N(1)=1;R5;N(1)=1;R6;N(1)=1;R7;N(1)=1;R8;N(1)=1;R9;N(1)=1;R10;N(1)=1;R11;N(1)=1;R12;N(1)=1;R13;N(1)=1;R14;N(1)=1;R15;N(1)=1;R16;N(1)=1;R17;N(1)=1;R18;N(1)=1;R19;N(1)=1;R20;R1;N(-1)=0;F(=)=Yes;R1;C1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('shown', '60');
        Observer.Expect('log', '85:R20;N(1)=1;R21;N(1)=1;R22;N(1)=1;R23;N(1)=1;R24;N(1)=1;R25;N(1)=1;R26;N(1)=1;R27;N(1)=1;R28;N(1)=1;R29;N(1)=1;R30;N(1)=1;R31;N(1)=1;R32;N(1)=1;R33;N(1)=1;R34;N(1)=1;R35;N(1)=1;R36;N(1)=1;R37;N(1)=1;R38;N(1)=1;R39;N(1)=1;R40;N(1)=1;R41;N(1)=1;R42;N(1)=1;R43;N(1)=1;R44;N(1)=1;R45;N(1)=1;R46;N(1)=1;R47;N(1)=1;R48;N(1)=1;R49;N(1)=1;R50;N(1)=1;R51;N(1)=1;R52;N(1)=1;R53;N(1)=1;R54;N(1)=1;R55;N(1)=1;R56;N(1)=1;R57;N(1)=1;R58;N(1)=1;R59;N(1)=1;R60;N(1)=0;F(=)=Yes;R60;C60');
        Observer.Verify();
    end;

    [Test]
    procedure Traced_OpenView_61Rows_Last()
    // CLAIM: on the traced page (its OnFindRecord and OnNextRecord log and pass through) opened with OpenView over 61 rows, Last() reads from row 20 to row 61 in one walk, then the last row once more with its OnAfterGetCurrRecord.
    var
        P: TestPage "PNL FP Traced";
    begin
        Initialize(61);
        P.OpenView();
        Observer.Observe('open', Log.Take());
        Observer.Observe('last', Format(P.Last()));
        Observer.Observe('shown', P.Id.Value());
        Observer.Observe('log', Log.Take());
        P.Close();
        Observer.Expect('open', '45:F(=><)=Yes;R1;N(1)=1;R2;N(1)=1;R3;N(1)=1;R4;N(1)=1;R5;N(1)=1;R6;N(1)=1;R7;N(1)=1;R8;N(1)=1;R9;N(1)=1;R10;N(1)=1;R11;N(1)=1;R12;N(1)=1;R13;N(1)=1;R14;N(1)=1;R15;N(1)=1;R16;N(1)=1;R17;N(1)=1;R18;N(1)=1;R19;N(1)=1;R20;R1;N(-1)=0;F(=)=Yes;R1;C1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('shown', '61');
        Observer.Expect('log', '87:R20;N(1)=1;R21;N(1)=1;R22;N(1)=1;R23;N(1)=1;R24;N(1)=1;R25;N(1)=1;R26;N(1)=1;R27;N(1)=1;R28;N(1)=1;R29;N(1)=1;R30;N(1)=1;R31;N(1)=1;R32;N(1)=1;R33;N(1)=1;R34;N(1)=1;R35;N(1)=1;R36;N(1)=1;R37;N(1)=1;R38;N(1)=1;R39;N(1)=1;R40;N(1)=1;R41;N(1)=1;R42;N(1)=1;R43;N(1)=1;R44;N(1)=1;R45;N(1)=1;R46;N(1)=1;R47;N(1)=1;R48;N(1)=1;R49;N(1)=1;R50;N(1)=1;R51;N(1)=1;R52;N(1)=1;R53;N(1)=1;R54;N(1)=1;R55;N(1)=1;R56;N(1)=1;R57;N(1)=1;R58;N(1)=1;R59;N(1)=1;R60;N(1)=1;R61;N(1)=0;F(=)=Yes;R61;C61');
        Observer.Verify();
    end;

    [Test]
    procedure Traced_OpenView_100Rows_Last()
    // CLAIM: on the traced page (its OnFindRecord and OnNextRecord log and pass through) opened with OpenView over 100 rows, Last() reads from row 20 to row 100 in one walk, then the last row once more with its OnAfterGetCurrRecord.
    var
        P: TestPage "PNL FP Traced";
    begin
        Initialize(100);
        P.OpenView();
        Observer.Observe('open', Log.Take());
        Observer.Observe('last', Format(P.Last()));
        Observer.Observe('shown', P.Id.Value());
        Observer.Observe('log', Log.Take());
        P.Close();
        Observer.Expect('open', '45:F(=><)=Yes;R1;N(1)=1;R2;N(1)=1;R3;N(1)=1;R4;N(1)=1;R5;N(1)=1;R6;N(1)=1;R7;N(1)=1;R8;N(1)=1;R9;N(1)=1;R10;N(1)=1;R11;N(1)=1;R12;N(1)=1;R13;N(1)=1;R14;N(1)=1;R15;N(1)=1;R16;N(1)=1;R17;N(1)=1;R18;N(1)=1;R19;N(1)=1;R20;R1;N(-1)=0;F(=)=Yes;R1;C1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('shown', '100');
        Observer.Expect('log', '165:R20;N(1)=1;R21;N(1)=1;R22;N(1)=1;R23;N(1)=1;R24;N(1)=1;R25;N(1)=1;R26;N(1)=1;R27;N(1)=1;R28;N(1)=1;R29;N(1)=1;R30;N(1)=1;R31;N(1)=1;R32;N(1)=1;R33;N(1)=1;R34;N(1)=1;R35;N(1)=1;R36;N(1)=1;R37;N(1)=1;R38;N(1)=1;R39;N(1)=1;R40;N(1)=1;R41;N(1)=1;R42;N(1)=1;R43;N(1)=1;R44;N(1)=1;R45;N(1)=1;R46;N(1)=1;R47;N(1)=1;R48;N(1)=1;R49;N(1)=1;R50;N(1)=1;R51;N(1)=1;R52;N(1)=1;R53;N(1)=1;R54;N(1)=1;R55;N(1)=1;R56;N(1)=1;R57;N(1)=1;R58;N(1)=1;R59;N(1)=1;R60;N(1)=1;R61;N(1)=1;R62;N(1)=1;R63;N(1)=1;R64;N(1)=1;R65;N(1)=1;R66;N(1)=1;R67;N(1)=1;R68;N(1)=1;R69;N(1)=1;R70;N(1)=1;R71;N(1)=1;R72;N(1)=1;R73;N(1)=1;R74;N(1)=1;R75;N(1)=1;R76;N(1)=1;R77;N(1)=1;R78;N(1)=1;R79;N(1)=1;R80;N(1)=1;R81;N(1)=1;R82;N(1)=1;R83;N(1)=1;R84;N(1)=1;R85;N(1)=1;R86;N(1)=1;R87;N(1)=1;R88;N(1)=1;R89;N(1)=1;R90;N(1)=1;R91;N(1)=1;R92;N(1)=1;R93;N(1)=1;R94;N(1)=1;R95;N(1)=1;R96;N(1)=1;R97;N(1)=1;R98;N(1)=1;R99;N(1)=1;R100;N(1)=0;F(=)=Yes;R100;C100');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_OpenView_25Rows_Last()
    // CLAIM: on the plain page (its OnFindRecord and OnNextRecord pass through) opened with OpenView over 25 rows, Last() reads from row 20 to row 25 in one walk, then the last row once more with its OnAfterGetCurrRecord.
    var
        P: TestPage "PNL FP Plain";
    begin
        Initialize(25);
        P.OpenView();
        Observer.Observe('open', Log.Take());
        Observer.Observe('last', Format(P.Last()));
        Observer.Observe('shown', P.Id.Value());
        Observer.Observe('log', Log.Take());
        P.Close();
        Observer.Expect('open', '23:R1;R2;R3;R4;R5;R6;R7;R8;R9;R10;R11;R12;R13;R14;R15;R16;R17;R18;R19;R20;R1;R1;C1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('shown', '25');
        Observer.Expect('log', '8:R20;R21;R22;R23;R24;R25;R25;C25');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_OpenView_40Rows_Last()
    // CLAIM: on the plain page (its OnFindRecord and OnNextRecord pass through) opened with OpenView over 40 rows, Last() reads from row 20 to row 40 in one walk, then the last row once more with its OnAfterGetCurrRecord.
    var
        P: TestPage "PNL FP Plain";
    begin
        Initialize(40);
        P.OpenView();
        Observer.Observe('open', Log.Take());
        Observer.Observe('last', Format(P.Last()));
        Observer.Observe('shown', P.Id.Value());
        Observer.Observe('log', Log.Take());
        P.Close();
        Observer.Expect('open', '23:R1;R2;R3;R4;R5;R6;R7;R8;R9;R10;R11;R12;R13;R14;R15;R16;R17;R18;R19;R20;R1;R1;C1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('shown', '40');
        Observer.Expect('log', '23:R20;R21;R22;R23;R24;R25;R26;R27;R28;R29;R30;R31;R32;R33;R34;R35;R36;R37;R38;R39;R40;R40;C40');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_OpenView_41Rows_Last()
    // CLAIM: on the plain page (its OnFindRecord and OnNextRecord pass through) opened with OpenView over 41 rows, Last() reads from row 20 to row 41 in one walk, then the last row once more with its OnAfterGetCurrRecord.
    var
        P: TestPage "PNL FP Plain";
    begin
        Initialize(41);
        P.OpenView();
        Observer.Observe('open', Log.Take());
        Observer.Observe('last', Format(P.Last()));
        Observer.Observe('shown', P.Id.Value());
        Observer.Observe('log', Log.Take());
        P.Close();
        Observer.Expect('open', '23:R1;R2;R3;R4;R5;R6;R7;R8;R9;R10;R11;R12;R13;R14;R15;R16;R17;R18;R19;R20;R1;R1;C1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('shown', '41');
        Observer.Expect('log', '24:R20;R21;R22;R23;R24;R25;R26;R27;R28;R29;R30;R31;R32;R33;R34;R35;R36;R37;R38;R39;R40;R41;R41;C41');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_OpenView_61Rows_Last()
    // CLAIM: on the plain page (its OnFindRecord and OnNextRecord pass through) opened with OpenView over 61 rows, Last() reads from row 20 to row 61 in one walk, then the last row once more with its OnAfterGetCurrRecord.
    var
        P: TestPage "PNL FP Plain";
    begin
        Initialize(61);
        P.OpenView();
        Observer.Observe('open', Log.Take());
        Observer.Observe('last', Format(P.Last()));
        Observer.Observe('shown', P.Id.Value());
        Observer.Observe('log', Log.Take());
        P.Close();
        Observer.Expect('open', '23:R1;R2;R3;R4;R5;R6;R7;R8;R9;R10;R11;R12;R13;R14;R15;R16;R17;R18;R19;R20;R1;R1;C1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('shown', '61');
        Observer.Expect('log', '44:R20;R21;R22;R23;R24;R25;R26;R27;R28;R29;R30;R31;R32;R33;R34;R35;R36;R37;R38;R39;R40;R41;R42;R43;R44;R45;R46;R47;R48;R49;R50;R51;R52;R53;R54;R55;R56;R57;R58;R59;R60;R61;R61;C61');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HandleTraced25')]
    procedure Traced_LookupVar_25Rows_Last()
    // CLAIM: on the traced page (its OnFindRecord and OnNextRecord log and pass through) opened with a Page variable with LookupMode(true) and RunModal, the handler calls Last() and OK over 25 rows, Last() reads from row 20 to row 25 in one walk, then the last row once more with its OnAfterGetCurrRecord.
    var
        Row: Record "PNL FP Row";
        Selected: Record "PNL FP Row";
        List: Page "PNL FP Traced";
        Action: Action;
    begin
        Initialize(25);
        List.LookupMode(true);
        Action := List.RunModal();
        Observer.Observe('action', Format(Action));
        List.GetRecord(Row);
        Observer.Observe('picked', Format(Row.Id));
        List.SetSelection(Selected);
        Observer.Observe('selection', Format(Selected.Count()) + ' ' + Selected.GetFilters());
        Observer.Observe('logAfter', Log.Take());
        Observer.Expect('open', '45:F(=>)=Yes;R1;N(1)=1;R2;N(1)=1;R3;N(1)=1;R4;N(1)=1;R5;N(1)=1;R6;N(1)=1;R7;N(1)=1;R8;N(1)=1;R9;N(1)=1;R10;N(1)=1;R11;N(1)=1;R12;N(1)=1;R13;N(1)=1;R14;N(1)=1;R15;N(1)=1;R16;N(1)=1;R17;N(1)=1;R18;N(1)=1;R19;N(1)=1;R20;R1;N(-1)=0;F(=)=Yes;R1;C1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('shown', '25');
        Observer.Expect('log', '15:R20;N(1)=1;R21;N(1)=1;R22;N(1)=1;R23;N(1)=1;R24;N(1)=1;R25;N(1)=0;F(=)=Yes;R25;C25');
        Observer.Expect('logAfterOk', '0:');
        Observer.Expect('action', 'LookupOK');
        Observer.Expect('picked', '25');
        Observer.Expect('selection', '1 Id: 25');
        Observer.Expect('logAfter', '0:');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure HandleTraced25(var P: TestPage "PNL FP Traced")
    begin
        Observer.Observe('open', Log.Take());
        Observer.Observe('last', Format(P.Last()));
        Observer.Observe('shown', P.Id.Value());
        Observer.Observe('log', Log.Take());
        P.OK().Invoke();
        Observer.Observe('logAfterOk', Log.Take());
    end;

    [Test]
    [HandlerFunctions('HandleTraced40')]
    procedure Traced_LookupVar_40Rows_Last()
    // CLAIM: on the traced page (its OnFindRecord and OnNextRecord log and pass through) opened with a Page variable with LookupMode(true) and RunModal, the handler calls Last() and OK over 40 rows, Last() reads from row 20 to row 40 in one walk, then the last row once more with its OnAfterGetCurrRecord.
    var
        Row: Record "PNL FP Row";
        Selected: Record "PNL FP Row";
        List: Page "PNL FP Traced";
        Action: Action;
    begin
        Initialize(40);
        List.LookupMode(true);
        Action := List.RunModal();
        Observer.Observe('action', Format(Action));
        List.GetRecord(Row);
        Observer.Observe('picked', Format(Row.Id));
        List.SetSelection(Selected);
        Observer.Observe('selection', Format(Selected.Count()) + ' ' + Selected.GetFilters());
        Observer.Observe('logAfter', Log.Take());
        Observer.Expect('open', '45:F(=>)=Yes;R1;N(1)=1;R2;N(1)=1;R3;N(1)=1;R4;N(1)=1;R5;N(1)=1;R6;N(1)=1;R7;N(1)=1;R8;N(1)=1;R9;N(1)=1;R10;N(1)=1;R11;N(1)=1;R12;N(1)=1;R13;N(1)=1;R14;N(1)=1;R15;N(1)=1;R16;N(1)=1;R17;N(1)=1;R18;N(1)=1;R19;N(1)=1;R20;R1;N(-1)=0;F(=)=Yes;R1;C1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('shown', '40');
        Observer.Expect('log', '45:R20;N(1)=1;R21;N(1)=1;R22;N(1)=1;R23;N(1)=1;R24;N(1)=1;R25;N(1)=1;R26;N(1)=1;R27;N(1)=1;R28;N(1)=1;R29;N(1)=1;R30;N(1)=1;R31;N(1)=1;R32;N(1)=1;R33;N(1)=1;R34;N(1)=1;R35;N(1)=1;R36;N(1)=1;R37;N(1)=1;R38;N(1)=1;R39;N(1)=1;R40;N(1)=0;F(=)=Yes;R40;C40');
        Observer.Expect('logAfterOk', '0:');
        Observer.Expect('action', 'LookupOK');
        Observer.Expect('picked', '40');
        Observer.Expect('selection', '1 Id: 40');
        Observer.Expect('logAfter', '0:');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure HandleTraced40(var P: TestPage "PNL FP Traced")
    begin
        Observer.Observe('open', Log.Take());
        Observer.Observe('last', Format(P.Last()));
        Observer.Observe('shown', P.Id.Value());
        Observer.Observe('log', Log.Take());
        P.OK().Invoke();
        Observer.Observe('logAfterOk', Log.Take());
    end;

    [Test]
    [HandlerFunctions('HandleTraced41')]
    procedure Traced_LookupVar_41Rows_Last()
    // CLAIM: on the traced page (its OnFindRecord and OnNextRecord log and pass through) opened with a Page variable with LookupMode(true) and RunModal, the handler calls Last() and OK over 41 rows, Last() reads from row 20 to row 41 in one walk, then the last row once more with its OnAfterGetCurrRecord.
    var
        Row: Record "PNL FP Row";
        Selected: Record "PNL FP Row";
        List: Page "PNL FP Traced";
        Action: Action;
    begin
        Initialize(41);
        List.LookupMode(true);
        Action := List.RunModal();
        Observer.Observe('action', Format(Action));
        List.GetRecord(Row);
        Observer.Observe('picked', Format(Row.Id));
        List.SetSelection(Selected);
        Observer.Observe('selection', Format(Selected.Count()) + ' ' + Selected.GetFilters());
        Observer.Observe('logAfter', Log.Take());
        Observer.Expect('open', '45:F(=>)=Yes;R1;N(1)=1;R2;N(1)=1;R3;N(1)=1;R4;N(1)=1;R5;N(1)=1;R6;N(1)=1;R7;N(1)=1;R8;N(1)=1;R9;N(1)=1;R10;N(1)=1;R11;N(1)=1;R12;N(1)=1;R13;N(1)=1;R14;N(1)=1;R15;N(1)=1;R16;N(1)=1;R17;N(1)=1;R18;N(1)=1;R19;N(1)=1;R20;R1;N(-1)=0;F(=)=Yes;R1;C1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('shown', '41');
        Observer.Expect('log', '47:R20;N(1)=1;R21;N(1)=1;R22;N(1)=1;R23;N(1)=1;R24;N(1)=1;R25;N(1)=1;R26;N(1)=1;R27;N(1)=1;R28;N(1)=1;R29;N(1)=1;R30;N(1)=1;R31;N(1)=1;R32;N(1)=1;R33;N(1)=1;R34;N(1)=1;R35;N(1)=1;R36;N(1)=1;R37;N(1)=1;R38;N(1)=1;R39;N(1)=1;R40;N(1)=1;R41;N(1)=0;F(=)=Yes;R41;C41');
        Observer.Expect('logAfterOk', '0:');
        Observer.Expect('action', 'LookupOK');
        Observer.Expect('picked', '41');
        Observer.Expect('selection', '1 Id: 41');
        Observer.Expect('logAfter', '0:');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure HandleTraced41(var P: TestPage "PNL FP Traced")
    begin
        Observer.Observe('open', Log.Take());
        Observer.Observe('last', Format(P.Last()));
        Observer.Observe('shown', P.Id.Value());
        Observer.Observe('log', Log.Take());
        P.OK().Invoke();
        Observer.Observe('logAfterOk', Log.Take());
    end;

    [Test]
    [HandlerFunctions('HandleTraced61')]
    procedure Traced_LookupVar_61Rows_Last()
    // CLAIM: on the traced page (its OnFindRecord and OnNextRecord log and pass through) opened with a Page variable with LookupMode(true) and RunModal, the handler calls Last() and OK over 61 rows, Last() reads from row 20 to row 61 in one walk, then the last row once more with its OnAfterGetCurrRecord.
    var
        Row: Record "PNL FP Row";
        Selected: Record "PNL FP Row";
        List: Page "PNL FP Traced";
        Action: Action;
    begin
        Initialize(61);
        List.LookupMode(true);
        Action := List.RunModal();
        Observer.Observe('action', Format(Action));
        List.GetRecord(Row);
        Observer.Observe('picked', Format(Row.Id));
        List.SetSelection(Selected);
        Observer.Observe('selection', Format(Selected.Count()) + ' ' + Selected.GetFilters());
        Observer.Observe('logAfter', Log.Take());
        Observer.Expect('open', '45:F(=>)=Yes;R1;N(1)=1;R2;N(1)=1;R3;N(1)=1;R4;N(1)=1;R5;N(1)=1;R6;N(1)=1;R7;N(1)=1;R8;N(1)=1;R9;N(1)=1;R10;N(1)=1;R11;N(1)=1;R12;N(1)=1;R13;N(1)=1;R14;N(1)=1;R15;N(1)=1;R16;N(1)=1;R17;N(1)=1;R18;N(1)=1;R19;N(1)=1;R20;R1;N(-1)=0;F(=)=Yes;R1;C1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('shown', '61');
        Observer.Expect('log', '87:R20;N(1)=1;R21;N(1)=1;R22;N(1)=1;R23;N(1)=1;R24;N(1)=1;R25;N(1)=1;R26;N(1)=1;R27;N(1)=1;R28;N(1)=1;R29;N(1)=1;R30;N(1)=1;R31;N(1)=1;R32;N(1)=1;R33;N(1)=1;R34;N(1)=1;R35;N(1)=1;R36;N(1)=1;R37;N(1)=1;R38;N(1)=1;R39;N(1)=1;R40;N(1)=1;R41;N(1)=1;R42;N(1)=1;R43;N(1)=1;R44;N(1)=1;R45;N(1)=1;R46;N(1)=1;R47;N(1)=1;R48;N(1)=1;R49;N(1)=1;R50;N(1)=1;R51;N(1)=1;R52;N(1)=1;R53;N(1)=1;R54;N(1)=1;R55;N(1)=1;R56;N(1)=1;R57;N(1)=1;R58;N(1)=1;R59;N(1)=1;R60;N(1)=1;R61;N(1)=0;F(=)=Yes;R61;C61');
        Observer.Expect('logAfterOk', '0:');
        Observer.Expect('action', 'LookupOK');
        Observer.Expect('picked', '61');
        Observer.Expect('selection', '1 Id: 61');
        Observer.Expect('logAfter', '0:');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure HandleTraced61(var P: TestPage "PNL FP Traced")
    begin
        Observer.Observe('open', Log.Take());
        Observer.Observe('last', Format(P.Last()));
        Observer.Observe('shown', P.Id.Value());
        Observer.Observe('log', Log.Take());
        P.OK().Invoke();
        Observer.Observe('logAfterOk', Log.Take());
    end;

    [Test]
    [HandlerFunctions('HandlePlain25')]
    procedure Plain_LookupVar_25Rows_Last()
    // CLAIM: on the plain page (its OnFindRecord and OnNextRecord pass through) opened with a Page variable with LookupMode(true) and RunModal, the handler calls Last() and OK over 25 rows, Last() reads from row 20 to row 25 in one walk, then the last row once more with its OnAfterGetCurrRecord.
    var
        Row: Record "PNL FP Row";
        Selected: Record "PNL FP Row";
        List: Page "PNL FP Plain";
        Action: Action;
    begin
        Initialize(25);
        List.LookupMode(true);
        Action := List.RunModal();
        Observer.Observe('action', Format(Action));
        List.GetRecord(Row);
        Observer.Observe('picked', Format(Row.Id));
        List.SetSelection(Selected);
        Observer.Observe('selection', Format(Selected.Count()) + ' ' + Selected.GetFilters());
        Observer.Observe('logAfter', Log.Take());
        Observer.Expect('open', '23:R1;R2;R3;R4;R5;R6;R7;R8;R9;R10;R11;R12;R13;R14;R15;R16;R17;R18;R19;R20;R1;R1;C1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('shown', '25');
        Observer.Expect('log', '8:R20;R21;R22;R23;R24;R25;R25;C25');
        Observer.Expect('logAfterOk', '0:');
        Observer.Expect('action', 'LookupOK');
        Observer.Expect('picked', '25');
        Observer.Expect('selection', '1 Id: 25');
        Observer.Expect('logAfter', '0:');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure HandlePlain25(var P: TestPage "PNL FP Plain")
    begin
        Observer.Observe('open', Log.Take());
        Observer.Observe('last', Format(P.Last()));
        Observer.Observe('shown', P.Id.Value());
        Observer.Observe('log', Log.Take());
        P.OK().Invoke();
        Observer.Observe('logAfterOk', Log.Take());
    end;

    [Test]
    [HandlerFunctions('HandlePlain40')]
    procedure Plain_LookupVar_40Rows_Last()
    // CLAIM: on the plain page (its OnFindRecord and OnNextRecord pass through) opened with a Page variable with LookupMode(true) and RunModal, the handler calls Last() and OK over 40 rows, Last() reads from row 20 to row 40 in one walk, then the last row once more with its OnAfterGetCurrRecord.
    var
        Row: Record "PNL FP Row";
        Selected: Record "PNL FP Row";
        List: Page "PNL FP Plain";
        Action: Action;
    begin
        Initialize(40);
        List.LookupMode(true);
        Action := List.RunModal();
        Observer.Observe('action', Format(Action));
        List.GetRecord(Row);
        Observer.Observe('picked', Format(Row.Id));
        List.SetSelection(Selected);
        Observer.Observe('selection', Format(Selected.Count()) + ' ' + Selected.GetFilters());
        Observer.Observe('logAfter', Log.Take());
        Observer.Expect('open', '23:R1;R2;R3;R4;R5;R6;R7;R8;R9;R10;R11;R12;R13;R14;R15;R16;R17;R18;R19;R20;R1;R1;C1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('shown', '40');
        Observer.Expect('log', '23:R20;R21;R22;R23;R24;R25;R26;R27;R28;R29;R30;R31;R32;R33;R34;R35;R36;R37;R38;R39;R40;R40;C40');
        Observer.Expect('logAfterOk', '0:');
        Observer.Expect('action', 'LookupOK');
        Observer.Expect('picked', '40');
        Observer.Expect('selection', '1 Id: 40');
        Observer.Expect('logAfter', '0:');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure HandlePlain40(var P: TestPage "PNL FP Plain")
    begin
        Observer.Observe('open', Log.Take());
        Observer.Observe('last', Format(P.Last()));
        Observer.Observe('shown', P.Id.Value());
        Observer.Observe('log', Log.Take());
        P.OK().Invoke();
        Observer.Observe('logAfterOk', Log.Take());
    end;

    [Test]
    [HandlerFunctions('HandlePlain41')]
    procedure Plain_LookupVar_41Rows_Last()
    // CLAIM: on the plain page (its OnFindRecord and OnNextRecord pass through) opened with a Page variable with LookupMode(true) and RunModal, the handler calls Last() and OK over 41 rows, Last() reads from row 20 to row 41 in one walk, then the last row once more with its OnAfterGetCurrRecord.
    var
        Row: Record "PNL FP Row";
        Selected: Record "PNL FP Row";
        List: Page "PNL FP Plain";
        Action: Action;
    begin
        Initialize(41);
        List.LookupMode(true);
        Action := List.RunModal();
        Observer.Observe('action', Format(Action));
        List.GetRecord(Row);
        Observer.Observe('picked', Format(Row.Id));
        List.SetSelection(Selected);
        Observer.Observe('selection', Format(Selected.Count()) + ' ' + Selected.GetFilters());
        Observer.Observe('logAfter', Log.Take());
        Observer.Expect('open', '23:R1;R2;R3;R4;R5;R6;R7;R8;R9;R10;R11;R12;R13;R14;R15;R16;R17;R18;R19;R20;R1;R1;C1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('shown', '41');
        Observer.Expect('log', '24:R20;R21;R22;R23;R24;R25;R26;R27;R28;R29;R30;R31;R32;R33;R34;R35;R36;R37;R38;R39;R40;R41;R41;C41');
        Observer.Expect('logAfterOk', '0:');
        Observer.Expect('action', 'LookupOK');
        Observer.Expect('picked', '41');
        Observer.Expect('selection', '1 Id: 41');
        Observer.Expect('logAfter', '0:');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure HandlePlain41(var P: TestPage "PNL FP Plain")
    begin
        Observer.Observe('open', Log.Take());
        Observer.Observe('last', Format(P.Last()));
        Observer.Observe('shown', P.Id.Value());
        Observer.Observe('log', Log.Take());
        P.OK().Invoke();
        Observer.Observe('logAfterOk', Log.Take());
    end;

    [Test]
    [HandlerFunctions('HandlePlain61')]
    procedure Plain_LookupVar_61Rows_Last()
    // CLAIM: on the plain page (its OnFindRecord and OnNextRecord pass through) opened with a Page variable with LookupMode(true) and RunModal, the handler calls Last() and OK over 61 rows, Last() reads from row 20 to row 61 in one walk, then the last row once more with its OnAfterGetCurrRecord.
    var
        Row: Record "PNL FP Row";
        Selected: Record "PNL FP Row";
        List: Page "PNL FP Plain";
        Action: Action;
    begin
        Initialize(61);
        List.LookupMode(true);
        Action := List.RunModal();
        Observer.Observe('action', Format(Action));
        List.GetRecord(Row);
        Observer.Observe('picked', Format(Row.Id));
        List.SetSelection(Selected);
        Observer.Observe('selection', Format(Selected.Count()) + ' ' + Selected.GetFilters());
        Observer.Observe('logAfter', Log.Take());
        Observer.Expect('open', '23:R1;R2;R3;R4;R5;R6;R7;R8;R9;R10;R11;R12;R13;R14;R15;R16;R17;R18;R19;R20;R1;R1;C1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('shown', '61');
        Observer.Expect('log', '44:R20;R21;R22;R23;R24;R25;R26;R27;R28;R29;R30;R31;R32;R33;R34;R35;R36;R37;R38;R39;R40;R41;R42;R43;R44;R45;R46;R47;R48;R49;R50;R51;R52;R53;R54;R55;R56;R57;R58;R59;R60;R61;R61;C61');
        Observer.Expect('logAfterOk', '0:');
        Observer.Expect('action', 'LookupOK');
        Observer.Expect('picked', '61');
        Observer.Expect('selection', '1 Id: 61');
        Observer.Expect('logAfter', '0:');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure HandlePlain61(var P: TestPage "PNL FP Plain")
    begin
        Observer.Observe('open', Log.Take());
        Observer.Observe('last', Format(P.Last()));
        Observer.Observe('shown', P.Id.Value());
        Observer.Observe('log', Log.Take());
        P.OK().Invoke();
        Observer.Observe('logAfterOk', Log.Take());
    end;
}
