// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testpage/testpage-last-method
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/triggers-auto/page/devenv-onaftergetrecord-page-trigger
// Scope: in-scope (Cloud). TestPage.
// local object: a repeater column whose source is a function (declared by the page or by a page extension), a list that offers the blank line
//   (Editable, OpenEdit) and the row count of the view decide the read log of Last() and the moves after it
// Fixtures used: Probe Observer (codeunit 69160); own objects 95205 to 95217
// Probe (al-runtime-rs issue 6924, runner PR 10951, review round 3): TestPage.Last() on a list page with 20 to 60 rows. Pages: without a column function
//   (R<id> = OnAfterGetRecord, C<id> = OnAfterGetCurrRecord), with a column Calc() of the page (F<id>), with a column ExtFn() added to the repeater by a
//   page extension (X<id>), each not editable (OpenView) or editable (OpenEdit; the list then offers the blank line), and an editable page without
//   OnAfterGetCurrRecord. Per cell: the log of the open, Last(), the column values and the log of every move after it (Previous, Next, First).
// Result (measured, identical on 27.5, 28.5 and 29.0): a view of 20 rows or fewer walks nothing: Last() logs only the shown row (R<n>;R<n>;C<n>, with a
//   column function: R<n>;R<n>;F<n>;C<n>;F<n>). From 21 rows on the walk starts at row 20 (R20, without a column call), reads every row up to the last one
//   with R<k> and, right after it, the column function (F<k> of the page, X<k> of a page extension), and ends on the shown row again; the same for 21, 25, 30,
//   39, 40, 41 and 60 rows, with no pause at 40. Reading the column value of the TestPage calls nothing; Previous, Next and First read only their
//   destination row. A list that offers the blank line (OpenEdit) reads the empty record after the walk: C0 (no R0; with a column function F0;C0;F0), before
//   the shown row; with 20 rows or fewer C0 comes first. Without OnAfterGetCurrRecord the blank line runs nothing but F0 (column function only), the final
//   re-read of the last row is not logged and Previous, Next and First log nothing. A lookup variable (LookupMode, RunModal) shows no blank line.
// Route: these cells open a list page with OpenView or OpenEdit, and the open reads rows 1 to 20. GoToKeyReadUpMatrix.al (RunModal with a handler on a descending view) reads 21 rows; the routes differ and no cell compares them.
// BC versions: 27, 28, 29

table 95205 "LLR Row"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; Id; Integer) { DataClassification = SystemMetadata; }
        field(2; Name; Text[30]) { DataClassification = SystemMetadata; }
    }
    keys { key(PK; Id) { Clustered = true; } }
}

codeunit 95206 "LLR Log"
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

page 95207 "LLR Plain"
{
    PageType = List;
    SourceTable = "LLR Row";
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

    trigger OnAfterGetRecord()
    begin
        Log.Add('R' + Format(Rec.Id));
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('C' + Format(Rec.Id));
    end;

    var
        Log: Codeunit "LLR Log";
}

page 95208 "LLR Fn"
{
    PageType = List;
    SourceTable = "LLR Row";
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
        Log: Codeunit "LLR Log";
}

page 95209 "LLR Ext Base"
{
    PageType = List;
    SourceTable = "LLR Row";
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

    trigger OnAfterGetRecord()
    begin
        Log.Add('R' + Format(Rec.Id));
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('C' + Format(Rec.Id));
    end;

    var
        Log: Codeunit "LLR Log";
}

pageextension 95210 "LLR Ext Base Ext" extends "LLR Ext Base"
{
    layout
    {
        addlast(Rows)
        {
            field(ExtCalc; ExtFn()) { ApplicationArea = All; }
        }
    }

    local procedure ExtFn(): Text
    begin
        ExtLog.Add('X' + Format(Rec.Id));
        exit('x' + Format(Rec.Id));
    end;

    var
        ExtLog: Codeunit "LLR Log";
}

page 95211 "LLR Edit"
{
    PageType = List;
    SourceTable = "LLR Row";
    ApplicationArea = All;
    UsageCategory = None;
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

    trigger OnAfterGetRecord()
    begin
        Log.Add('R' + Format(Rec.Id));
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('C' + Format(Rec.Id));
    end;

    var
        Log: Codeunit "LLR Log";
}

page 95212 "LLR Edit NoC"
{
    PageType = List;
    SourceTable = "LLR Row";
    ApplicationArea = All;
    UsageCategory = None;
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

    trigger OnAfterGetRecord()
    begin
        Log.Add('R' + Format(Rec.Id));
    end;

    var
        Log: Codeunit "LLR Log";
}

page 95213 "LLR Fn Edit"
{
    PageType = List;
    SourceTable = "LLR Row";
    ApplicationArea = All;
    UsageCategory = None;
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
        Log: Codeunit "LLR Log";
}

page 95214 "LLR Ext Edit Base"
{
    PageType = List;
    SourceTable = "LLR Row";
    ApplicationArea = All;
    UsageCategory = None;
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

    trigger OnAfterGetRecord()
    begin
        Log.Add('R' + Format(Rec.Id));
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('C' + Format(Rec.Id));
    end;

    var
        Log: Codeunit "LLR Log";
}

pageextension 95215 "LLR Ext Edit Ext" extends "LLR Ext Edit Base"
{
    layout
    {
        addlast(Rows)
        {
            field(ExtCalc; ExtFn()) { ApplicationArea = All; }
        }
    }

    local procedure ExtFn(): Text
    begin
        ExtLog.Add('X' + Format(Rec.Id));
        exit('x' + Format(Rec.Id));
    end;

    var
        ExtLog: Codeunit "LLR Log";
}

page 95216 "LLR Fn Edit NoC"
{
    PageType = List;
    SourceTable = "LLR Row";
    ApplicationArea = All;
    UsageCategory = None;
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

    local procedure Calc(): Text
    begin
        Log.Add('F' + Format(Rec.Id));
        exit('v' + Format(Rec.Id));
    end;

    var
        Log: Codeunit "LLR Log";
}

codeunit 95217 "LLR Count Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LLR Log";

    local procedure Initialize(Count: Integer)
    var
        Row: Record "LLR Row";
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
    procedure Plain_OpenView_20Rows()
    // CLAIM: 20 rows: OpenView() reads 23 entries; Last() Yes, row 20, 3 row trigger entries; Previous() Yes, row 19, 3 row trigger entries; Next() Yes, row 20, 3 row trigger entries; First() Yes, row 1, 3 row trigger entries
    var
        P: TestPage "LLR Plain";
    begin
        Initialize(20);
        P.OpenView();
        Observer.Observe('open', Log.Take());
        Observer.Observe('last', Format(P.Last()));
        Observer.Observe('lastShown', P.Id.Value());
        Observer.Observe('lastLog', Log.Take());
        Observer.Observe('prev', Format(P.Previous()));
        Observer.Observe('prevShown', P.Id.Value());
        Observer.Observe('prevLog', Log.Take());
        Observer.Observe('next', Format(P.Next()));
        Observer.Observe('nextShown', P.Id.Value());
        Observer.Observe('nextLog', Log.Take());
        Observer.Observe('first', Format(P.First()));
        Observer.Observe('firstShown', P.Id.Value());
        Observer.Observe('firstLog', Log.Take());
        P.Close();
        Observer.Expect('open', '23:R1;R2;R3;R4;R5;R6;R7;R8;R9;R10;R11;R12;R13;R14;R15;R16;R17;R18;R19;R20;R1;R1;C1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('lastShown', '20');
        Observer.Expect('lastLog', '3:R20;R20;C20');
        Observer.Expect('prev', 'Yes');
        Observer.Expect('prevShown', '19');
        Observer.Expect('prevLog', '3:R19;R19;C19');
        Observer.Expect('next', 'Yes');
        Observer.Expect('nextShown', '20');
        Observer.Expect('nextLog', '3:R20;R20;C20');
        Observer.Expect('first', 'Yes');
        Observer.Expect('firstShown', '1');
        Observer.Expect('firstLog', '3:R1;R1;C1');
        Observer.Verify();
    end;



    [Test]
    procedure Plain_OpenView_21Rows()
    // CLAIM: 21 rows: OpenView() reads 23 entries; Last() Yes, row 21, 4 row trigger entries; Previous() Yes, row 20, 3 row trigger entries; Next() Yes, row 21, 3 row trigger entries; First() Yes, row 1, 3 row trigger entries
    var
        P: TestPage "LLR Plain";
    begin
        Initialize(21);
        P.OpenView();
        Observer.Observe('open', Log.Take());
        Observer.Observe('last', Format(P.Last()));
        Observer.Observe('lastShown', P.Id.Value());
        Observer.Observe('lastLog', Log.Take());
        Observer.Observe('prev', Format(P.Previous()));
        Observer.Observe('prevShown', P.Id.Value());
        Observer.Observe('prevLog', Log.Take());
        Observer.Observe('next', Format(P.Next()));
        Observer.Observe('nextShown', P.Id.Value());
        Observer.Observe('nextLog', Log.Take());
        Observer.Observe('first', Format(P.First()));
        Observer.Observe('firstShown', P.Id.Value());
        Observer.Observe('firstLog', Log.Take());
        P.Close();
        Observer.Expect('open', '23:R1;R2;R3;R4;R5;R6;R7;R8;R9;R10;R11;R12;R13;R14;R15;R16;R17;R18;R19;R20;R1;R1;C1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('lastShown', '21');
        Observer.Expect('lastLog', '4:R20;R21;R21;C21');
        Observer.Expect('prev', 'Yes');
        Observer.Expect('prevShown', '20');
        Observer.Expect('prevLog', '3:R20;R20;C20');
        Observer.Expect('next', 'Yes');
        Observer.Expect('nextShown', '21');
        Observer.Expect('nextLog', '3:R21;R21;C21');
        Observer.Expect('first', 'Yes');
        Observer.Expect('firstShown', '1');
        Observer.Expect('firstLog', '3:R1;R1;C1');
        Observer.Verify();
    end;



    [Test]
    procedure Plain_OpenView_30Rows()
    // CLAIM: 30 rows: OpenView() reads 23 entries; Last() Yes, row 30, 13 row trigger entries; Previous() Yes, row 29, 3 row trigger entries; Next() Yes, row 30, 3 row trigger entries; First() Yes, row 1, 3 row trigger entries
    var
        P: TestPage "LLR Plain";
    begin
        Initialize(30);
        P.OpenView();
        Observer.Observe('open', Log.Take());
        Observer.Observe('last', Format(P.Last()));
        Observer.Observe('lastShown', P.Id.Value());
        Observer.Observe('lastLog', Log.Take());
        Observer.Observe('prev', Format(P.Previous()));
        Observer.Observe('prevShown', P.Id.Value());
        Observer.Observe('prevLog', Log.Take());
        Observer.Observe('next', Format(P.Next()));
        Observer.Observe('nextShown', P.Id.Value());
        Observer.Observe('nextLog', Log.Take());
        Observer.Observe('first', Format(P.First()));
        Observer.Observe('firstShown', P.Id.Value());
        Observer.Observe('firstLog', Log.Take());
        P.Close();
        Observer.Expect('open', '23:R1;R2;R3;R4;R5;R6;R7;R8;R9;R10;R11;R12;R13;R14;R15;R16;R17;R18;R19;R20;R1;R1;C1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('lastShown', '30');
        Observer.Expect('lastLog', '13:R20;R21;R22;R23;R24;R25;R26;R27;R28;R29;R30;R30;C30');
        Observer.Expect('prev', 'Yes');
        Observer.Expect('prevShown', '29');
        Observer.Expect('prevLog', '3:R29;R29;C29');
        Observer.Expect('next', 'Yes');
        Observer.Expect('nextShown', '30');
        Observer.Expect('nextLog', '3:R30;R30;C30');
        Observer.Expect('first', 'Yes');
        Observer.Expect('firstShown', '1');
        Observer.Expect('firstLog', '3:R1;R1;C1');
        Observer.Verify();
    end;



    [Test]
    procedure Plain_OpenView_39Rows()
    // CLAIM: 39 rows: OpenView() reads 23 entries; Last() Yes, row 39, 22 row trigger entries; Previous() Yes, row 38, 3 row trigger entries; Next() Yes, row 39, 3 row trigger entries; First() Yes, row 1, 3 row trigger entries
    var
        P: TestPage "LLR Plain";
    begin
        Initialize(39);
        P.OpenView();
        Observer.Observe('open', Log.Take());
        Observer.Observe('last', Format(P.Last()));
        Observer.Observe('lastShown', P.Id.Value());
        Observer.Observe('lastLog', Log.Take());
        Observer.Observe('prev', Format(P.Previous()));
        Observer.Observe('prevShown', P.Id.Value());
        Observer.Observe('prevLog', Log.Take());
        Observer.Observe('next', Format(P.Next()));
        Observer.Observe('nextShown', P.Id.Value());
        Observer.Observe('nextLog', Log.Take());
        Observer.Observe('first', Format(P.First()));
        Observer.Observe('firstShown', P.Id.Value());
        Observer.Observe('firstLog', Log.Take());
        P.Close();
        Observer.Expect('open', '23:R1;R2;R3;R4;R5;R6;R7;R8;R9;R10;R11;R12;R13;R14;R15;R16;R17;R18;R19;R20;R1;R1;C1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('lastShown', '39');
        Observer.Expect('lastLog', '22:R20;R21;R22;R23;R24;R25;R26;R27;R28;R29;R30;R31;R32;R33;R34;R35;R36;R37;R38;R39;R39;C39');
        Observer.Expect('prev', 'Yes');
        Observer.Expect('prevShown', '38');
        Observer.Expect('prevLog', '3:R38;R38;C38');
        Observer.Expect('next', 'Yes');
        Observer.Expect('nextShown', '39');
        Observer.Expect('nextLog', '3:R39;R39;C39');
        Observer.Expect('first', 'Yes');
        Observer.Expect('firstShown', '1');
        Observer.Expect('firstLog', '3:R1;R1;C1');
        Observer.Verify();
    end;



    [Test]
    procedure Plain_OpenView_40Rows()
    // CLAIM: 40 rows: OpenView() reads 23 entries; Last() Yes, row 40, 23 row trigger entries; Previous() Yes, row 39, 3 row trigger entries; Next() Yes, row 40, 3 row trigger entries; First() Yes, row 1, 3 row trigger entries
    var
        P: TestPage "LLR Plain";
    begin
        Initialize(40);
        P.OpenView();
        Observer.Observe('open', Log.Take());
        Observer.Observe('last', Format(P.Last()));
        Observer.Observe('lastShown', P.Id.Value());
        Observer.Observe('lastLog', Log.Take());
        Observer.Observe('prev', Format(P.Previous()));
        Observer.Observe('prevShown', P.Id.Value());
        Observer.Observe('prevLog', Log.Take());
        Observer.Observe('next', Format(P.Next()));
        Observer.Observe('nextShown', P.Id.Value());
        Observer.Observe('nextLog', Log.Take());
        Observer.Observe('first', Format(P.First()));
        Observer.Observe('firstShown', P.Id.Value());
        Observer.Observe('firstLog', Log.Take());
        P.Close();
        Observer.Expect('open', '23:R1;R2;R3;R4;R5;R6;R7;R8;R9;R10;R11;R12;R13;R14;R15;R16;R17;R18;R19;R20;R1;R1;C1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('lastShown', '40');
        Observer.Expect('lastLog', '23:R20;R21;R22;R23;R24;R25;R26;R27;R28;R29;R30;R31;R32;R33;R34;R35;R36;R37;R38;R39;R40;R40;C40');
        Observer.Expect('prev', 'Yes');
        Observer.Expect('prevShown', '39');
        Observer.Expect('prevLog', '3:R39;R39;C39');
        Observer.Expect('next', 'Yes');
        Observer.Expect('nextShown', '40');
        Observer.Expect('nextLog', '3:R40;R40;C40');
        Observer.Expect('first', 'Yes');
        Observer.Expect('firstShown', '1');
        Observer.Expect('firstLog', '3:R1;R1;C1');
        Observer.Verify();
    end;



    [Test]
    procedure Plain_OpenView_41Rows()
    // CLAIM: 41 rows: OpenView() reads 23 entries; Last() Yes, row 41, 24 row trigger entries; Previous() Yes, row 40, 3 row trigger entries; Next() Yes, row 41, 3 row trigger entries; First() Yes, row 1, 3 row trigger entries
    var
        P: TestPage "LLR Plain";
    begin
        Initialize(41);
        P.OpenView();
        Observer.Observe('open', Log.Take());
        Observer.Observe('last', Format(P.Last()));
        Observer.Observe('lastShown', P.Id.Value());
        Observer.Observe('lastLog', Log.Take());
        Observer.Observe('prev', Format(P.Previous()));
        Observer.Observe('prevShown', P.Id.Value());
        Observer.Observe('prevLog', Log.Take());
        Observer.Observe('next', Format(P.Next()));
        Observer.Observe('nextShown', P.Id.Value());
        Observer.Observe('nextLog', Log.Take());
        Observer.Observe('first', Format(P.First()));
        Observer.Observe('firstShown', P.Id.Value());
        Observer.Observe('firstLog', Log.Take());
        P.Close();
        Observer.Expect('open', '23:R1;R2;R3;R4;R5;R6;R7;R8;R9;R10;R11;R12;R13;R14;R15;R16;R17;R18;R19;R20;R1;R1;C1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('lastShown', '41');
        Observer.Expect('lastLog', '24:R20;R21;R22;R23;R24;R25;R26;R27;R28;R29;R30;R31;R32;R33;R34;R35;R36;R37;R38;R39;R40;R41;R41;C41');
        Observer.Expect('prev', 'Yes');
        Observer.Expect('prevShown', '40');
        Observer.Expect('prevLog', '3:R40;R40;C40');
        Observer.Expect('next', 'Yes');
        Observer.Expect('nextShown', '41');
        Observer.Expect('nextLog', '3:R41;R41;C41');
        Observer.Expect('first', 'Yes');
        Observer.Expect('firstShown', '1');
        Observer.Expect('firstLog', '3:R1;R1;C1');
        Observer.Verify();
    end;



    [Test]
    procedure Plain_OpenView_60Rows()
    // CLAIM: 60 rows: OpenView() reads 23 entries; Last() Yes, row 60, 43 row trigger entries; Previous() Yes, row 59, 3 row trigger entries; Next() Yes, row 60, 3 row trigger entries; First() Yes, row 1, 3 row trigger entries
    var
        P: TestPage "LLR Plain";
    begin
        Initialize(60);
        P.OpenView();
        Observer.Observe('open', Log.Take());
        Observer.Observe('last', Format(P.Last()));
        Observer.Observe('lastShown', P.Id.Value());
        Observer.Observe('lastLog', Log.Take());
        Observer.Observe('prev', Format(P.Previous()));
        Observer.Observe('prevShown', P.Id.Value());
        Observer.Observe('prevLog', Log.Take());
        Observer.Observe('next', Format(P.Next()));
        Observer.Observe('nextShown', P.Id.Value());
        Observer.Observe('nextLog', Log.Take());
        Observer.Observe('first', Format(P.First()));
        Observer.Observe('firstShown', P.Id.Value());
        Observer.Observe('firstLog', Log.Take());
        P.Close();
        Observer.Expect('open', '23:R1;R2;R3;R4;R5;R6;R7;R8;R9;R10;R11;R12;R13;R14;R15;R16;R17;R18;R19;R20;R1;R1;C1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('lastShown', '60');
        Observer.Expect('lastLog', '43:R20;R21;R22;R23;R24;R25;R26;R27;R28;R29;R30;R31;R32;R33;R34;R35;R36;R37;R38;R39;R40;R41;R42;R43;R44;R45;R46;R47;R48;R49;R50;R51;R52;R53;R54;R55;R56;R57;R58;R59;R60;R60;C60');
        Observer.Expect('prev', 'Yes');
        Observer.Expect('prevShown', '59');
        Observer.Expect('prevLog', '3:R59;R59;C59');
        Observer.Expect('next', 'Yes');
        Observer.Expect('nextShown', '60');
        Observer.Expect('nextLog', '3:R60;R60;C60');
        Observer.Expect('first', 'Yes');
        Observer.Expect('firstShown', '1');
        Observer.Expect('firstLog', '3:R1;R1;C1');
        Observer.Verify();
    end;



    [Test]
    procedure Fn_OpenView_20Rows()
    // CLAIM: 20 rows: OpenView() reads 45 entries; Last() Yes, row 20, 5 row trigger entries; Previous() Yes, row 19, 5 row trigger entries; Next() Yes, row 20, 5 row trigger entries; First() Yes, row 1, 5 row trigger entries
    var
        P: TestPage "LLR Fn";
    begin
        Initialize(20);
        P.OpenView();
        Observer.Observe('open', Log.Take());
        Observer.Observe('last', Format(P.Last()));
        Observer.Observe('lastShown', P.Id.Value());
        Observer.Observe('lastLog', Log.Take());
        Observer.Observe('lastValCalcCol', P.CalcCol.Value());
        Observer.Observe('lastValLogCalcCol', Log.Take());
        Observer.Observe('prev', Format(P.Previous()));
        Observer.Observe('prevShown', P.Id.Value());
        Observer.Observe('prevLog', Log.Take());
        Observer.Observe('prevValCalcCol', P.CalcCol.Value());
        Observer.Observe('prevValLogCalcCol', Log.Take());
        Observer.Observe('next', Format(P.Next()));
        Observer.Observe('nextShown', P.Id.Value());
        Observer.Observe('nextLog', Log.Take());
        Observer.Observe('nextValCalcCol', P.CalcCol.Value());
        Observer.Observe('nextValLogCalcCol', Log.Take());
        Observer.Observe('first', Format(P.First()));
        Observer.Observe('firstShown', P.Id.Value());
        Observer.Observe('firstLog', Log.Take());
        Observer.Observe('firstValCalcCol', P.CalcCol.Value());
        Observer.Observe('firstValLogCalcCol', Log.Take());
        P.Close();
        Observer.Expect('open', '45:R1;F1;R2;F2;R3;F3;R4;F4;R5;F5;R6;F6;R7;F7;R8;F8;R9;F9;R10;F10;R11;F11;R12;F12;R13;F13;R14;F14;R15;F15;R16;F16;R17;F17;R18;F18;R19;F19;R20;F20;R1;R1;F1;C1;F1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('lastShown', '20');
        Observer.Expect('lastLog', '5:R20;R20;F20;C20;F20');
        Observer.Expect('lastValCalcCol', 'v20');
        Observer.Expect('lastValLogCalcCol', '0:');
        Observer.Expect('prev', 'Yes');
        Observer.Expect('prevShown', '19');
        Observer.Expect('prevLog', '5:R19;R19;F19;C19;F19');
        Observer.Expect('prevValCalcCol', 'v19');
        Observer.Expect('prevValLogCalcCol', '0:');
        Observer.Expect('next', 'Yes');
        Observer.Expect('nextShown', '20');
        Observer.Expect('nextLog', '5:R20;R20;F20;C20;F20');
        Observer.Expect('nextValCalcCol', 'v20');
        Observer.Expect('nextValLogCalcCol', '0:');
        Observer.Expect('first', 'Yes');
        Observer.Expect('firstShown', '1');
        Observer.Expect('firstLog', '5:R1;R1;F1;C1;F1');
        Observer.Expect('firstValCalcCol', 'v1');
        Observer.Expect('firstValLogCalcCol', '0:');
        Observer.Verify();
    end;



    [Test]
    procedure Fn_OpenView_21Rows()
    // CLAIM: 21 rows: OpenView() reads 45 entries; Last() Yes, row 21, 7 row trigger entries; Previous() Yes, row 20, 5 row trigger entries; Next() Yes, row 21, 5 row trigger entries; First() Yes, row 1, 5 row trigger entries
    var
        P: TestPage "LLR Fn";
    begin
        Initialize(21);
        P.OpenView();
        Observer.Observe('open', Log.Take());
        Observer.Observe('last', Format(P.Last()));
        Observer.Observe('lastShown', P.Id.Value());
        Observer.Observe('lastLog', Log.Take());
        Observer.Observe('lastValCalcCol', P.CalcCol.Value());
        Observer.Observe('lastValLogCalcCol', Log.Take());
        Observer.Observe('prev', Format(P.Previous()));
        Observer.Observe('prevShown', P.Id.Value());
        Observer.Observe('prevLog', Log.Take());
        Observer.Observe('prevValCalcCol', P.CalcCol.Value());
        Observer.Observe('prevValLogCalcCol', Log.Take());
        Observer.Observe('next', Format(P.Next()));
        Observer.Observe('nextShown', P.Id.Value());
        Observer.Observe('nextLog', Log.Take());
        Observer.Observe('nextValCalcCol', P.CalcCol.Value());
        Observer.Observe('nextValLogCalcCol', Log.Take());
        Observer.Observe('first', Format(P.First()));
        Observer.Observe('firstShown', P.Id.Value());
        Observer.Observe('firstLog', Log.Take());
        Observer.Observe('firstValCalcCol', P.CalcCol.Value());
        Observer.Observe('firstValLogCalcCol', Log.Take());
        P.Close();
        Observer.Expect('open', '45:R1;F1;R2;F2;R3;F3;R4;F4;R5;F5;R6;F6;R7;F7;R8;F8;R9;F9;R10;F10;R11;F11;R12;F12;R13;F13;R14;F14;R15;F15;R16;F16;R17;F17;R18;F18;R19;F19;R20;F20;R1;R1;F1;C1;F1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('lastShown', '21');
        Observer.Expect('lastLog', '7:R20;R21;F21;R21;F21;C21;F21');
        Observer.Expect('lastValCalcCol', 'v21');
        Observer.Expect('lastValLogCalcCol', '0:');
        Observer.Expect('prev', 'Yes');
        Observer.Expect('prevShown', '20');
        Observer.Expect('prevLog', '5:R20;R20;F20;C20;F20');
        Observer.Expect('prevValCalcCol', 'v20');
        Observer.Expect('prevValLogCalcCol', '0:');
        Observer.Expect('next', 'Yes');
        Observer.Expect('nextShown', '21');
        Observer.Expect('nextLog', '5:R21;R21;F21;C21;F21');
        Observer.Expect('nextValCalcCol', 'v21');
        Observer.Expect('nextValLogCalcCol', '0:');
        Observer.Expect('first', 'Yes');
        Observer.Expect('firstShown', '1');
        Observer.Expect('firstLog', '5:R1;R1;F1;C1;F1');
        Observer.Expect('firstValCalcCol', 'v1');
        Observer.Expect('firstValLogCalcCol', '0:');
        Observer.Verify();
    end;



    [Test]
    procedure Fn_OpenView_25Rows()
    // CLAIM: 25 rows: OpenView() reads 45 entries; Last() Yes, row 25, 15 row trigger entries; Previous() Yes, row 24, 5 row trigger entries; Next() Yes, row 25, 5 row trigger entries; First() Yes, row 1, 5 row trigger entries
    var
        P: TestPage "LLR Fn";
    begin
        Initialize(25);
        P.OpenView();
        Observer.Observe('open', Log.Take());
        Observer.Observe('last', Format(P.Last()));
        Observer.Observe('lastShown', P.Id.Value());
        Observer.Observe('lastLog', Log.Take());
        Observer.Observe('lastValCalcCol', P.CalcCol.Value());
        Observer.Observe('lastValLogCalcCol', Log.Take());
        Observer.Observe('prev', Format(P.Previous()));
        Observer.Observe('prevShown', P.Id.Value());
        Observer.Observe('prevLog', Log.Take());
        Observer.Observe('prevValCalcCol', P.CalcCol.Value());
        Observer.Observe('prevValLogCalcCol', Log.Take());
        Observer.Observe('next', Format(P.Next()));
        Observer.Observe('nextShown', P.Id.Value());
        Observer.Observe('nextLog', Log.Take());
        Observer.Observe('nextValCalcCol', P.CalcCol.Value());
        Observer.Observe('nextValLogCalcCol', Log.Take());
        Observer.Observe('first', Format(P.First()));
        Observer.Observe('firstShown', P.Id.Value());
        Observer.Observe('firstLog', Log.Take());
        Observer.Observe('firstValCalcCol', P.CalcCol.Value());
        Observer.Observe('firstValLogCalcCol', Log.Take());
        P.Close();
        Observer.Expect('open', '45:R1;F1;R2;F2;R3;F3;R4;F4;R5;F5;R6;F6;R7;F7;R8;F8;R9;F9;R10;F10;R11;F11;R12;F12;R13;F13;R14;F14;R15;F15;R16;F16;R17;F17;R18;F18;R19;F19;R20;F20;R1;R1;F1;C1;F1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('lastShown', '25');
        Observer.Expect('lastLog', '15:R20;R21;F21;R22;F22;R23;F23;R24;F24;R25;F25;R25;F25;C25;F25');
        Observer.Expect('lastValCalcCol', 'v25');
        Observer.Expect('lastValLogCalcCol', '0:');
        Observer.Expect('prev', 'Yes');
        Observer.Expect('prevShown', '24');
        Observer.Expect('prevLog', '5:R24;R24;F24;C24;F24');
        Observer.Expect('prevValCalcCol', 'v24');
        Observer.Expect('prevValLogCalcCol', '0:');
        Observer.Expect('next', 'Yes');
        Observer.Expect('nextShown', '25');
        Observer.Expect('nextLog', '5:R25;R25;F25;C25;F25');
        Observer.Expect('nextValCalcCol', 'v25');
        Observer.Expect('nextValLogCalcCol', '0:');
        Observer.Expect('first', 'Yes');
        Observer.Expect('firstShown', '1');
        Observer.Expect('firstLog', '5:R1;R1;F1;C1;F1');
        Observer.Expect('firstValCalcCol', 'v1');
        Observer.Expect('firstValLogCalcCol', '0:');
        Observer.Verify();
    end;



    [Test]
    procedure Fn_OpenView_30Rows()
    // CLAIM: 30 rows: OpenView() reads 45 entries; Last() Yes, row 30, 25 row trigger entries; Previous() Yes, row 29, 5 row trigger entries; Next() Yes, row 30, 5 row trigger entries; First() Yes, row 1, 5 row trigger entries
    var
        P: TestPage "LLR Fn";
    begin
        Initialize(30);
        P.OpenView();
        Observer.Observe('open', Log.Take());
        Observer.Observe('last', Format(P.Last()));
        Observer.Observe('lastShown', P.Id.Value());
        Observer.Observe('lastLog', Log.Take());
        Observer.Observe('lastValCalcCol', P.CalcCol.Value());
        Observer.Observe('lastValLogCalcCol', Log.Take());
        Observer.Observe('prev', Format(P.Previous()));
        Observer.Observe('prevShown', P.Id.Value());
        Observer.Observe('prevLog', Log.Take());
        Observer.Observe('prevValCalcCol', P.CalcCol.Value());
        Observer.Observe('prevValLogCalcCol', Log.Take());
        Observer.Observe('next', Format(P.Next()));
        Observer.Observe('nextShown', P.Id.Value());
        Observer.Observe('nextLog', Log.Take());
        Observer.Observe('nextValCalcCol', P.CalcCol.Value());
        Observer.Observe('nextValLogCalcCol', Log.Take());
        Observer.Observe('first', Format(P.First()));
        Observer.Observe('firstShown', P.Id.Value());
        Observer.Observe('firstLog', Log.Take());
        Observer.Observe('firstValCalcCol', P.CalcCol.Value());
        Observer.Observe('firstValLogCalcCol', Log.Take());
        P.Close();
        Observer.Expect('open', '45:R1;F1;R2;F2;R3;F3;R4;F4;R5;F5;R6;F6;R7;F7;R8;F8;R9;F9;R10;F10;R11;F11;R12;F12;R13;F13;R14;F14;R15;F15;R16;F16;R17;F17;R18;F18;R19;F19;R20;F20;R1;R1;F1;C1;F1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('lastShown', '30');
        Observer.Expect('lastLog', '25:R20;R21;F21;R22;F22;R23;F23;R24;F24;R25;F25;R26;F26;R27;F27;R28;F28;R29;F29;R30;F30;R30;F30;C30;F30');
        Observer.Expect('lastValCalcCol', 'v30');
        Observer.Expect('lastValLogCalcCol', '0:');
        Observer.Expect('prev', 'Yes');
        Observer.Expect('prevShown', '29');
        Observer.Expect('prevLog', '5:R29;R29;F29;C29;F29');
        Observer.Expect('prevValCalcCol', 'v29');
        Observer.Expect('prevValLogCalcCol', '0:');
        Observer.Expect('next', 'Yes');
        Observer.Expect('nextShown', '30');
        Observer.Expect('nextLog', '5:R30;R30;F30;C30;F30');
        Observer.Expect('nextValCalcCol', 'v30');
        Observer.Expect('nextValLogCalcCol', '0:');
        Observer.Expect('first', 'Yes');
        Observer.Expect('firstShown', '1');
        Observer.Expect('firstLog', '5:R1;R1;F1;C1;F1');
        Observer.Expect('firstValCalcCol', 'v1');
        Observer.Expect('firstValLogCalcCol', '0:');
        Observer.Verify();
    end;



    [Test]
    procedure Fn_OpenView_39Rows()
    // CLAIM: 39 rows: OpenView() reads 45 entries; Last() Yes, row 39, 43 row trigger entries; Previous() Yes, row 38, 5 row trigger entries; Next() Yes, row 39, 5 row trigger entries; First() Yes, row 1, 5 row trigger entries
    var
        P: TestPage "LLR Fn";
    begin
        Initialize(39);
        P.OpenView();
        Observer.Observe('open', Log.Take());
        Observer.Observe('last', Format(P.Last()));
        Observer.Observe('lastShown', P.Id.Value());
        Observer.Observe('lastLog', Log.Take());
        Observer.Observe('lastValCalcCol', P.CalcCol.Value());
        Observer.Observe('lastValLogCalcCol', Log.Take());
        Observer.Observe('prev', Format(P.Previous()));
        Observer.Observe('prevShown', P.Id.Value());
        Observer.Observe('prevLog', Log.Take());
        Observer.Observe('prevValCalcCol', P.CalcCol.Value());
        Observer.Observe('prevValLogCalcCol', Log.Take());
        Observer.Observe('next', Format(P.Next()));
        Observer.Observe('nextShown', P.Id.Value());
        Observer.Observe('nextLog', Log.Take());
        Observer.Observe('nextValCalcCol', P.CalcCol.Value());
        Observer.Observe('nextValLogCalcCol', Log.Take());
        Observer.Observe('first', Format(P.First()));
        Observer.Observe('firstShown', P.Id.Value());
        Observer.Observe('firstLog', Log.Take());
        Observer.Observe('firstValCalcCol', P.CalcCol.Value());
        Observer.Observe('firstValLogCalcCol', Log.Take());
        P.Close();
        Observer.Expect('open', '45:R1;F1;R2;F2;R3;F3;R4;F4;R5;F5;R6;F6;R7;F7;R8;F8;R9;F9;R10;F10;R11;F11;R12;F12;R13;F13;R14;F14;R15;F15;R16;F16;R17;F17;R18;F18;R19;F19;R20;F20;R1;R1;F1;C1;F1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('lastShown', '39');
        Observer.Expect('lastLog', '43:R20;R21;F21;R22;F22;R23;F23;R24;F24;R25;F25;R26;F26;R27;F27;R28;F28;R29;F29;R30;F30;R31;F31;R32;F32;R33;F33;R34;F34;R35;F35;R36;F36;R37;F37;R38;F38;R39;F39;R39;F39;C39;F39');
        Observer.Expect('lastValCalcCol', 'v39');
        Observer.Expect('lastValLogCalcCol', '0:');
        Observer.Expect('prev', 'Yes');
        Observer.Expect('prevShown', '38');
        Observer.Expect('prevLog', '5:R38;R38;F38;C38;F38');
        Observer.Expect('prevValCalcCol', 'v38');
        Observer.Expect('prevValLogCalcCol', '0:');
        Observer.Expect('next', 'Yes');
        Observer.Expect('nextShown', '39');
        Observer.Expect('nextLog', '5:R39;R39;F39;C39;F39');
        Observer.Expect('nextValCalcCol', 'v39');
        Observer.Expect('nextValLogCalcCol', '0:');
        Observer.Expect('first', 'Yes');
        Observer.Expect('firstShown', '1');
        Observer.Expect('firstLog', '5:R1;R1;F1;C1;F1');
        Observer.Expect('firstValCalcCol', 'v1');
        Observer.Expect('firstValLogCalcCol', '0:');
        Observer.Verify();
    end;



    [Test]
    procedure Fn_OpenView_40Rows()
    // CLAIM: 40 rows: OpenView() reads 45 entries; Last() Yes, row 40, 45 row trigger entries; Previous() Yes, row 39, 5 row trigger entries; Next() Yes, row 40, 5 row trigger entries; First() Yes, row 1, 5 row trigger entries
    var
        P: TestPage "LLR Fn";
    begin
        Initialize(40);
        P.OpenView();
        Observer.Observe('open', Log.Take());
        Observer.Observe('last', Format(P.Last()));
        Observer.Observe('lastShown', P.Id.Value());
        Observer.Observe('lastLog', Log.Take());
        Observer.Observe('lastValCalcCol', P.CalcCol.Value());
        Observer.Observe('lastValLogCalcCol', Log.Take());
        Observer.Observe('prev', Format(P.Previous()));
        Observer.Observe('prevShown', P.Id.Value());
        Observer.Observe('prevLog', Log.Take());
        Observer.Observe('prevValCalcCol', P.CalcCol.Value());
        Observer.Observe('prevValLogCalcCol', Log.Take());
        Observer.Observe('next', Format(P.Next()));
        Observer.Observe('nextShown', P.Id.Value());
        Observer.Observe('nextLog', Log.Take());
        Observer.Observe('nextValCalcCol', P.CalcCol.Value());
        Observer.Observe('nextValLogCalcCol', Log.Take());
        Observer.Observe('first', Format(P.First()));
        Observer.Observe('firstShown', P.Id.Value());
        Observer.Observe('firstLog', Log.Take());
        Observer.Observe('firstValCalcCol', P.CalcCol.Value());
        Observer.Observe('firstValLogCalcCol', Log.Take());
        P.Close();
        Observer.Expect('open', '45:R1;F1;R2;F2;R3;F3;R4;F4;R5;F5;R6;F6;R7;F7;R8;F8;R9;F9;R10;F10;R11;F11;R12;F12;R13;F13;R14;F14;R15;F15;R16;F16;R17;F17;R18;F18;R19;F19;R20;F20;R1;R1;F1;C1;F1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('lastShown', '40');
        Observer.Expect('lastLog', '45:R20;R21;F21;R22;F22;R23;F23;R24;F24;R25;F25;R26;F26;R27;F27;R28;F28;R29;F29;R30;F30;R31;F31;R32;F32;R33;F33;R34;F34;R35;F35;R36;F36;R37;F37;R38;F38;R39;F39;R40;F40;R40;F40;C40;F40');
        Observer.Expect('lastValCalcCol', 'v40');
        Observer.Expect('lastValLogCalcCol', '0:');
        Observer.Expect('prev', 'Yes');
        Observer.Expect('prevShown', '39');
        Observer.Expect('prevLog', '5:R39;R39;F39;C39;F39');
        Observer.Expect('prevValCalcCol', 'v39');
        Observer.Expect('prevValLogCalcCol', '0:');
        Observer.Expect('next', 'Yes');
        Observer.Expect('nextShown', '40');
        Observer.Expect('nextLog', '5:R40;R40;F40;C40;F40');
        Observer.Expect('nextValCalcCol', 'v40');
        Observer.Expect('nextValLogCalcCol', '0:');
        Observer.Expect('first', 'Yes');
        Observer.Expect('firstShown', '1');
        Observer.Expect('firstLog', '5:R1;R1;F1;C1;F1');
        Observer.Expect('firstValCalcCol', 'v1');
        Observer.Expect('firstValLogCalcCol', '0:');
        Observer.Verify();
    end;



    [Test]
    procedure Fn_OpenView_41Rows()
    // CLAIM: 41 rows: OpenView() reads 45 entries; Last() Yes, row 41, 47 row trigger entries; Previous() Yes, row 40, 5 row trigger entries; Next() Yes, row 41, 5 row trigger entries; First() Yes, row 1, 5 row trigger entries
    var
        P: TestPage "LLR Fn";
    begin
        Initialize(41);
        P.OpenView();
        Observer.Observe('open', Log.Take());
        Observer.Observe('last', Format(P.Last()));
        Observer.Observe('lastShown', P.Id.Value());
        Observer.Observe('lastLog', Log.Take());
        Observer.Observe('lastValCalcCol', P.CalcCol.Value());
        Observer.Observe('lastValLogCalcCol', Log.Take());
        Observer.Observe('prev', Format(P.Previous()));
        Observer.Observe('prevShown', P.Id.Value());
        Observer.Observe('prevLog', Log.Take());
        Observer.Observe('prevValCalcCol', P.CalcCol.Value());
        Observer.Observe('prevValLogCalcCol', Log.Take());
        Observer.Observe('next', Format(P.Next()));
        Observer.Observe('nextShown', P.Id.Value());
        Observer.Observe('nextLog', Log.Take());
        Observer.Observe('nextValCalcCol', P.CalcCol.Value());
        Observer.Observe('nextValLogCalcCol', Log.Take());
        Observer.Observe('first', Format(P.First()));
        Observer.Observe('firstShown', P.Id.Value());
        Observer.Observe('firstLog', Log.Take());
        Observer.Observe('firstValCalcCol', P.CalcCol.Value());
        Observer.Observe('firstValLogCalcCol', Log.Take());
        P.Close();
        Observer.Expect('open', '45:R1;F1;R2;F2;R3;F3;R4;F4;R5;F5;R6;F6;R7;F7;R8;F8;R9;F9;R10;F10;R11;F11;R12;F12;R13;F13;R14;F14;R15;F15;R16;F16;R17;F17;R18;F18;R19;F19;R20;F20;R1;R1;F1;C1;F1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('lastShown', '41');
        Observer.Expect('lastLog', '47:R20;R21;F21;R22;F22;R23;F23;R24;F24;R25;F25;R26;F26;R27;F27;R28;F28;R29;F29;R30;F30;R31;F31;R32;F32;R33;F33;R34;F34;R35;F35;R36;F36;R37;F37;R38;F38;R39;F39;R40;F40;R41;F41;R41;F41;C41;F41');
        Observer.Expect('lastValCalcCol', 'v41');
        Observer.Expect('lastValLogCalcCol', '0:');
        Observer.Expect('prev', 'Yes');
        Observer.Expect('prevShown', '40');
        Observer.Expect('prevLog', '5:R40;R40;F40;C40;F40');
        Observer.Expect('prevValCalcCol', 'v40');
        Observer.Expect('prevValLogCalcCol', '0:');
        Observer.Expect('next', 'Yes');
        Observer.Expect('nextShown', '41');
        Observer.Expect('nextLog', '5:R41;R41;F41;C41;F41');
        Observer.Expect('nextValCalcCol', 'v41');
        Observer.Expect('nextValLogCalcCol', '0:');
        Observer.Expect('first', 'Yes');
        Observer.Expect('firstShown', '1');
        Observer.Expect('firstLog', '5:R1;R1;F1;C1;F1');
        Observer.Expect('firstValCalcCol', 'v1');
        Observer.Expect('firstValLogCalcCol', '0:');
        Observer.Verify();
    end;



    [Test]
    procedure Fn_OpenView_60Rows()
    // CLAIM: 60 rows: OpenView() reads 45 entries; Last() Yes, row 60, 85 row trigger entries; Previous() Yes, row 59, 5 row trigger entries; Next() Yes, row 60, 5 row trigger entries; First() Yes, row 1, 5 row trigger entries
    var
        P: TestPage "LLR Fn";
    begin
        Initialize(60);
        P.OpenView();
        Observer.Observe('open', Log.Take());
        Observer.Observe('last', Format(P.Last()));
        Observer.Observe('lastShown', P.Id.Value());
        Observer.Observe('lastLog', Log.Take());
        Observer.Observe('lastValCalcCol', P.CalcCol.Value());
        Observer.Observe('lastValLogCalcCol', Log.Take());
        Observer.Observe('prev', Format(P.Previous()));
        Observer.Observe('prevShown', P.Id.Value());
        Observer.Observe('prevLog', Log.Take());
        Observer.Observe('prevValCalcCol', P.CalcCol.Value());
        Observer.Observe('prevValLogCalcCol', Log.Take());
        Observer.Observe('next', Format(P.Next()));
        Observer.Observe('nextShown', P.Id.Value());
        Observer.Observe('nextLog', Log.Take());
        Observer.Observe('nextValCalcCol', P.CalcCol.Value());
        Observer.Observe('nextValLogCalcCol', Log.Take());
        Observer.Observe('first', Format(P.First()));
        Observer.Observe('firstShown', P.Id.Value());
        Observer.Observe('firstLog', Log.Take());
        Observer.Observe('firstValCalcCol', P.CalcCol.Value());
        Observer.Observe('firstValLogCalcCol', Log.Take());
        P.Close();
        Observer.Expect('open', '45:R1;F1;R2;F2;R3;F3;R4;F4;R5;F5;R6;F6;R7;F7;R8;F8;R9;F9;R10;F10;R11;F11;R12;F12;R13;F13;R14;F14;R15;F15;R16;F16;R17;F17;R18;F18;R19;F19;R20;F20;R1;R1;F1;C1;F1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('lastShown', '60');
        Observer.Expect('lastLog', '85:R20;R21;F21;R22;F22;R23;F23;R24;F24;R25;F25;R26;F26;R27;F27;R28;F28;R29;F29;R30;F30;R31;F31;R32;F32;R33;F33;R34;F34;R35;F35;R36;F36;R37;F37;R38;F38;R39;F39;R40;F40;R41;F41;R42;F42;R43;F43;R44;F44;R45;F45;R46;F46;R47;F47;R48;F48;R49;F49;R50;F50;R51;F51;R52;F52;R53;F53;R54;F54;R55;F55;R56;F56;R57;F57;R58;F58;R59;F59;R60;F60;R60;F60;C60;F60');
        Observer.Expect('lastValCalcCol', 'v60');
        Observer.Expect('lastValLogCalcCol', '0:');
        Observer.Expect('prev', 'Yes');
        Observer.Expect('prevShown', '59');
        Observer.Expect('prevLog', '5:R59;R59;F59;C59;F59');
        Observer.Expect('prevValCalcCol', 'v59');
        Observer.Expect('prevValLogCalcCol', '0:');
        Observer.Expect('next', 'Yes');
        Observer.Expect('nextShown', '60');
        Observer.Expect('nextLog', '5:R60;R60;F60;C60;F60');
        Observer.Expect('nextValCalcCol', 'v60');
        Observer.Expect('nextValLogCalcCol', '0:');
        Observer.Expect('first', 'Yes');
        Observer.Expect('firstShown', '1');
        Observer.Expect('firstLog', '5:R1;R1;F1;C1;F1');
        Observer.Expect('firstValCalcCol', 'v1');
        Observer.Expect('firstValLogCalcCol', '0:');
        Observer.Verify();
    end;



    [Test]
    procedure ExtBase_OpenView_20Rows()
    // CLAIM: 20 rows: OpenView() reads 45 entries; Last() Yes, row 20, 5 row trigger entries; Previous() Yes, row 19, 5 row trigger entries; Next() Yes, row 20, 5 row trigger entries; First() Yes, row 1, 5 row trigger entries
    var
        P: TestPage "LLR Ext Base";
    begin
        Initialize(20);
        P.OpenView();
        Observer.Observe('open', Log.Take());
        Observer.Observe('last', Format(P.Last()));
        Observer.Observe('lastShown', P.Id.Value());
        Observer.Observe('lastLog', Log.Take());
        Observer.Observe('lastValExtCalc', P.ExtCalc.Value());
        Observer.Observe('lastValLogExtCalc', Log.Take());
        Observer.Observe('prev', Format(P.Previous()));
        Observer.Observe('prevShown', P.Id.Value());
        Observer.Observe('prevLog', Log.Take());
        Observer.Observe('prevValExtCalc', P.ExtCalc.Value());
        Observer.Observe('prevValLogExtCalc', Log.Take());
        Observer.Observe('next', Format(P.Next()));
        Observer.Observe('nextShown', P.Id.Value());
        Observer.Observe('nextLog', Log.Take());
        Observer.Observe('nextValExtCalc', P.ExtCalc.Value());
        Observer.Observe('nextValLogExtCalc', Log.Take());
        Observer.Observe('first', Format(P.First()));
        Observer.Observe('firstShown', P.Id.Value());
        Observer.Observe('firstLog', Log.Take());
        Observer.Observe('firstValExtCalc', P.ExtCalc.Value());
        Observer.Observe('firstValLogExtCalc', Log.Take());
        P.Close();
        Observer.Expect('open', '45:R1;X1;R2;X2;R3;X3;R4;X4;R5;X5;R6;X6;R7;X7;R8;X8;R9;X9;R10;X10;R11;X11;R12;X12;R13;X13;R14;X14;R15;X15;R16;X16;R17;X17;R18;X18;R19;X19;R20;X20;R1;R1;X1;C1;X1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('lastShown', '20');
        Observer.Expect('lastLog', '5:R20;R20;X20;C20;X20');
        Observer.Expect('lastValExtCalc', 'x20');
        Observer.Expect('lastValLogExtCalc', '0:');
        Observer.Expect('prev', 'Yes');
        Observer.Expect('prevShown', '19');
        Observer.Expect('prevLog', '5:R19;R19;X19;C19;X19');
        Observer.Expect('prevValExtCalc', 'x19');
        Observer.Expect('prevValLogExtCalc', '0:');
        Observer.Expect('next', 'Yes');
        Observer.Expect('nextShown', '20');
        Observer.Expect('nextLog', '5:R20;R20;X20;C20;X20');
        Observer.Expect('nextValExtCalc', 'x20');
        Observer.Expect('nextValLogExtCalc', '0:');
        Observer.Expect('first', 'Yes');
        Observer.Expect('firstShown', '1');
        Observer.Expect('firstLog', '5:R1;R1;X1;C1;X1');
        Observer.Expect('firstValExtCalc', 'x1');
        Observer.Expect('firstValLogExtCalc', '0:');
        Observer.Verify();
    end;



    [Test]
    procedure ExtBase_OpenView_21Rows()
    // CLAIM: 21 rows: OpenView() reads 45 entries; Last() Yes, row 21, 7 row trigger entries; Previous() Yes, row 20, 5 row trigger entries; Next() Yes, row 21, 5 row trigger entries; First() Yes, row 1, 5 row trigger entries
    var
        P: TestPage "LLR Ext Base";
    begin
        Initialize(21);
        P.OpenView();
        Observer.Observe('open', Log.Take());
        Observer.Observe('last', Format(P.Last()));
        Observer.Observe('lastShown', P.Id.Value());
        Observer.Observe('lastLog', Log.Take());
        Observer.Observe('lastValExtCalc', P.ExtCalc.Value());
        Observer.Observe('lastValLogExtCalc', Log.Take());
        Observer.Observe('prev', Format(P.Previous()));
        Observer.Observe('prevShown', P.Id.Value());
        Observer.Observe('prevLog', Log.Take());
        Observer.Observe('prevValExtCalc', P.ExtCalc.Value());
        Observer.Observe('prevValLogExtCalc', Log.Take());
        Observer.Observe('next', Format(P.Next()));
        Observer.Observe('nextShown', P.Id.Value());
        Observer.Observe('nextLog', Log.Take());
        Observer.Observe('nextValExtCalc', P.ExtCalc.Value());
        Observer.Observe('nextValLogExtCalc', Log.Take());
        Observer.Observe('first', Format(P.First()));
        Observer.Observe('firstShown', P.Id.Value());
        Observer.Observe('firstLog', Log.Take());
        Observer.Observe('firstValExtCalc', P.ExtCalc.Value());
        Observer.Observe('firstValLogExtCalc', Log.Take());
        P.Close();
        Observer.Expect('open', '45:R1;X1;R2;X2;R3;X3;R4;X4;R5;X5;R6;X6;R7;X7;R8;X8;R9;X9;R10;X10;R11;X11;R12;X12;R13;X13;R14;X14;R15;X15;R16;X16;R17;X17;R18;X18;R19;X19;R20;X20;R1;R1;X1;C1;X1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('lastShown', '21');
        Observer.Expect('lastLog', '7:R20;R21;X21;R21;X21;C21;X21');
        Observer.Expect('lastValExtCalc', 'x21');
        Observer.Expect('lastValLogExtCalc', '0:');
        Observer.Expect('prev', 'Yes');
        Observer.Expect('prevShown', '20');
        Observer.Expect('prevLog', '5:R20;R20;X20;C20;X20');
        Observer.Expect('prevValExtCalc', 'x20');
        Observer.Expect('prevValLogExtCalc', '0:');
        Observer.Expect('next', 'Yes');
        Observer.Expect('nextShown', '21');
        Observer.Expect('nextLog', '5:R21;R21;X21;C21;X21');
        Observer.Expect('nextValExtCalc', 'x21');
        Observer.Expect('nextValLogExtCalc', '0:');
        Observer.Expect('first', 'Yes');
        Observer.Expect('firstShown', '1');
        Observer.Expect('firstLog', '5:R1;R1;X1;C1;X1');
        Observer.Expect('firstValExtCalc', 'x1');
        Observer.Expect('firstValLogExtCalc', '0:');
        Observer.Verify();
    end;



    [Test]
    procedure ExtBase_OpenView_25Rows()
    // CLAIM: 25 rows: OpenView() reads 45 entries; Last() Yes, row 25, 15 row trigger entries; Previous() Yes, row 24, 5 row trigger entries; Next() Yes, row 25, 5 row trigger entries; First() Yes, row 1, 5 row trigger entries
    var
        P: TestPage "LLR Ext Base";
    begin
        Initialize(25);
        P.OpenView();
        Observer.Observe('open', Log.Take());
        Observer.Observe('last', Format(P.Last()));
        Observer.Observe('lastShown', P.Id.Value());
        Observer.Observe('lastLog', Log.Take());
        Observer.Observe('lastValExtCalc', P.ExtCalc.Value());
        Observer.Observe('lastValLogExtCalc', Log.Take());
        Observer.Observe('prev', Format(P.Previous()));
        Observer.Observe('prevShown', P.Id.Value());
        Observer.Observe('prevLog', Log.Take());
        Observer.Observe('prevValExtCalc', P.ExtCalc.Value());
        Observer.Observe('prevValLogExtCalc', Log.Take());
        Observer.Observe('next', Format(P.Next()));
        Observer.Observe('nextShown', P.Id.Value());
        Observer.Observe('nextLog', Log.Take());
        Observer.Observe('nextValExtCalc', P.ExtCalc.Value());
        Observer.Observe('nextValLogExtCalc', Log.Take());
        Observer.Observe('first', Format(P.First()));
        Observer.Observe('firstShown', P.Id.Value());
        Observer.Observe('firstLog', Log.Take());
        Observer.Observe('firstValExtCalc', P.ExtCalc.Value());
        Observer.Observe('firstValLogExtCalc', Log.Take());
        P.Close();
        Observer.Expect('open', '45:R1;X1;R2;X2;R3;X3;R4;X4;R5;X5;R6;X6;R7;X7;R8;X8;R9;X9;R10;X10;R11;X11;R12;X12;R13;X13;R14;X14;R15;X15;R16;X16;R17;X17;R18;X18;R19;X19;R20;X20;R1;R1;X1;C1;X1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('lastShown', '25');
        Observer.Expect('lastLog', '15:R20;R21;X21;R22;X22;R23;X23;R24;X24;R25;X25;R25;X25;C25;X25');
        Observer.Expect('lastValExtCalc', 'x25');
        Observer.Expect('lastValLogExtCalc', '0:');
        Observer.Expect('prev', 'Yes');
        Observer.Expect('prevShown', '24');
        Observer.Expect('prevLog', '5:R24;R24;X24;C24;X24');
        Observer.Expect('prevValExtCalc', 'x24');
        Observer.Expect('prevValLogExtCalc', '0:');
        Observer.Expect('next', 'Yes');
        Observer.Expect('nextShown', '25');
        Observer.Expect('nextLog', '5:R25;R25;X25;C25;X25');
        Observer.Expect('nextValExtCalc', 'x25');
        Observer.Expect('nextValLogExtCalc', '0:');
        Observer.Expect('first', 'Yes');
        Observer.Expect('firstShown', '1');
        Observer.Expect('firstLog', '5:R1;R1;X1;C1;X1');
        Observer.Expect('firstValExtCalc', 'x1');
        Observer.Expect('firstValLogExtCalc', '0:');
        Observer.Verify();
    end;



    [Test]
    procedure ExtBase_OpenView_30Rows()
    // CLAIM: 30 rows: OpenView() reads 45 entries; Last() Yes, row 30, 25 row trigger entries; Previous() Yes, row 29, 5 row trigger entries; Next() Yes, row 30, 5 row trigger entries; First() Yes, row 1, 5 row trigger entries
    var
        P: TestPage "LLR Ext Base";
    begin
        Initialize(30);
        P.OpenView();
        Observer.Observe('open', Log.Take());
        Observer.Observe('last', Format(P.Last()));
        Observer.Observe('lastShown', P.Id.Value());
        Observer.Observe('lastLog', Log.Take());
        Observer.Observe('lastValExtCalc', P.ExtCalc.Value());
        Observer.Observe('lastValLogExtCalc', Log.Take());
        Observer.Observe('prev', Format(P.Previous()));
        Observer.Observe('prevShown', P.Id.Value());
        Observer.Observe('prevLog', Log.Take());
        Observer.Observe('prevValExtCalc', P.ExtCalc.Value());
        Observer.Observe('prevValLogExtCalc', Log.Take());
        Observer.Observe('next', Format(P.Next()));
        Observer.Observe('nextShown', P.Id.Value());
        Observer.Observe('nextLog', Log.Take());
        Observer.Observe('nextValExtCalc', P.ExtCalc.Value());
        Observer.Observe('nextValLogExtCalc', Log.Take());
        Observer.Observe('first', Format(P.First()));
        Observer.Observe('firstShown', P.Id.Value());
        Observer.Observe('firstLog', Log.Take());
        Observer.Observe('firstValExtCalc', P.ExtCalc.Value());
        Observer.Observe('firstValLogExtCalc', Log.Take());
        P.Close();
        Observer.Expect('open', '45:R1;X1;R2;X2;R3;X3;R4;X4;R5;X5;R6;X6;R7;X7;R8;X8;R9;X9;R10;X10;R11;X11;R12;X12;R13;X13;R14;X14;R15;X15;R16;X16;R17;X17;R18;X18;R19;X19;R20;X20;R1;R1;X1;C1;X1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('lastShown', '30');
        Observer.Expect('lastLog', '25:R20;R21;X21;R22;X22;R23;X23;R24;X24;R25;X25;R26;X26;R27;X27;R28;X28;R29;X29;R30;X30;R30;X30;C30;X30');
        Observer.Expect('lastValExtCalc', 'x30');
        Observer.Expect('lastValLogExtCalc', '0:');
        Observer.Expect('prev', 'Yes');
        Observer.Expect('prevShown', '29');
        Observer.Expect('prevLog', '5:R29;R29;X29;C29;X29');
        Observer.Expect('prevValExtCalc', 'x29');
        Observer.Expect('prevValLogExtCalc', '0:');
        Observer.Expect('next', 'Yes');
        Observer.Expect('nextShown', '30');
        Observer.Expect('nextLog', '5:R30;R30;X30;C30;X30');
        Observer.Expect('nextValExtCalc', 'x30');
        Observer.Expect('nextValLogExtCalc', '0:');
        Observer.Expect('first', 'Yes');
        Observer.Expect('firstShown', '1');
        Observer.Expect('firstLog', '5:R1;R1;X1;C1;X1');
        Observer.Expect('firstValExtCalc', 'x1');
        Observer.Expect('firstValLogExtCalc', '0:');
        Observer.Verify();
    end;



    [Test]
    procedure ExtBase_OpenView_39Rows()
    // CLAIM: 39 rows: OpenView() reads 45 entries; Last() Yes, row 39, 43 row trigger entries; Previous() Yes, row 38, 5 row trigger entries; Next() Yes, row 39, 5 row trigger entries; First() Yes, row 1, 5 row trigger entries
    var
        P: TestPage "LLR Ext Base";
    begin
        Initialize(39);
        P.OpenView();
        Observer.Observe('open', Log.Take());
        Observer.Observe('last', Format(P.Last()));
        Observer.Observe('lastShown', P.Id.Value());
        Observer.Observe('lastLog', Log.Take());
        Observer.Observe('lastValExtCalc', P.ExtCalc.Value());
        Observer.Observe('lastValLogExtCalc', Log.Take());
        Observer.Observe('prev', Format(P.Previous()));
        Observer.Observe('prevShown', P.Id.Value());
        Observer.Observe('prevLog', Log.Take());
        Observer.Observe('prevValExtCalc', P.ExtCalc.Value());
        Observer.Observe('prevValLogExtCalc', Log.Take());
        Observer.Observe('next', Format(P.Next()));
        Observer.Observe('nextShown', P.Id.Value());
        Observer.Observe('nextLog', Log.Take());
        Observer.Observe('nextValExtCalc', P.ExtCalc.Value());
        Observer.Observe('nextValLogExtCalc', Log.Take());
        Observer.Observe('first', Format(P.First()));
        Observer.Observe('firstShown', P.Id.Value());
        Observer.Observe('firstLog', Log.Take());
        Observer.Observe('firstValExtCalc', P.ExtCalc.Value());
        Observer.Observe('firstValLogExtCalc', Log.Take());
        P.Close();
        Observer.Expect('open', '45:R1;X1;R2;X2;R3;X3;R4;X4;R5;X5;R6;X6;R7;X7;R8;X8;R9;X9;R10;X10;R11;X11;R12;X12;R13;X13;R14;X14;R15;X15;R16;X16;R17;X17;R18;X18;R19;X19;R20;X20;R1;R1;X1;C1;X1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('lastShown', '39');
        Observer.Expect('lastLog', '43:R20;R21;X21;R22;X22;R23;X23;R24;X24;R25;X25;R26;X26;R27;X27;R28;X28;R29;X29;R30;X30;R31;X31;R32;X32;R33;X33;R34;X34;R35;X35;R36;X36;R37;X37;R38;X38;R39;X39;R39;X39;C39;X39');
        Observer.Expect('lastValExtCalc', 'x39');
        Observer.Expect('lastValLogExtCalc', '0:');
        Observer.Expect('prev', 'Yes');
        Observer.Expect('prevShown', '38');
        Observer.Expect('prevLog', '5:R38;R38;X38;C38;X38');
        Observer.Expect('prevValExtCalc', 'x38');
        Observer.Expect('prevValLogExtCalc', '0:');
        Observer.Expect('next', 'Yes');
        Observer.Expect('nextShown', '39');
        Observer.Expect('nextLog', '5:R39;R39;X39;C39;X39');
        Observer.Expect('nextValExtCalc', 'x39');
        Observer.Expect('nextValLogExtCalc', '0:');
        Observer.Expect('first', 'Yes');
        Observer.Expect('firstShown', '1');
        Observer.Expect('firstLog', '5:R1;R1;X1;C1;X1');
        Observer.Expect('firstValExtCalc', 'x1');
        Observer.Expect('firstValLogExtCalc', '0:');
        Observer.Verify();
    end;



    [Test]
    procedure ExtBase_OpenView_40Rows()
    // CLAIM: 40 rows: OpenView() reads 45 entries; Last() Yes, row 40, 45 row trigger entries; Previous() Yes, row 39, 5 row trigger entries; Next() Yes, row 40, 5 row trigger entries; First() Yes, row 1, 5 row trigger entries
    var
        P: TestPage "LLR Ext Base";
    begin
        Initialize(40);
        P.OpenView();
        Observer.Observe('open', Log.Take());
        Observer.Observe('last', Format(P.Last()));
        Observer.Observe('lastShown', P.Id.Value());
        Observer.Observe('lastLog', Log.Take());
        Observer.Observe('lastValExtCalc', P.ExtCalc.Value());
        Observer.Observe('lastValLogExtCalc', Log.Take());
        Observer.Observe('prev', Format(P.Previous()));
        Observer.Observe('prevShown', P.Id.Value());
        Observer.Observe('prevLog', Log.Take());
        Observer.Observe('prevValExtCalc', P.ExtCalc.Value());
        Observer.Observe('prevValLogExtCalc', Log.Take());
        Observer.Observe('next', Format(P.Next()));
        Observer.Observe('nextShown', P.Id.Value());
        Observer.Observe('nextLog', Log.Take());
        Observer.Observe('nextValExtCalc', P.ExtCalc.Value());
        Observer.Observe('nextValLogExtCalc', Log.Take());
        Observer.Observe('first', Format(P.First()));
        Observer.Observe('firstShown', P.Id.Value());
        Observer.Observe('firstLog', Log.Take());
        Observer.Observe('firstValExtCalc', P.ExtCalc.Value());
        Observer.Observe('firstValLogExtCalc', Log.Take());
        P.Close();
        Observer.Expect('open', '45:R1;X1;R2;X2;R3;X3;R4;X4;R5;X5;R6;X6;R7;X7;R8;X8;R9;X9;R10;X10;R11;X11;R12;X12;R13;X13;R14;X14;R15;X15;R16;X16;R17;X17;R18;X18;R19;X19;R20;X20;R1;R1;X1;C1;X1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('lastShown', '40');
        Observer.Expect('lastLog', '45:R20;R21;X21;R22;X22;R23;X23;R24;X24;R25;X25;R26;X26;R27;X27;R28;X28;R29;X29;R30;X30;R31;X31;R32;X32;R33;X33;R34;X34;R35;X35;R36;X36;R37;X37;R38;X38;R39;X39;R40;X40;R40;X40;C40;X40');
        Observer.Expect('lastValExtCalc', 'x40');
        Observer.Expect('lastValLogExtCalc', '0:');
        Observer.Expect('prev', 'Yes');
        Observer.Expect('prevShown', '39');
        Observer.Expect('prevLog', '5:R39;R39;X39;C39;X39');
        Observer.Expect('prevValExtCalc', 'x39');
        Observer.Expect('prevValLogExtCalc', '0:');
        Observer.Expect('next', 'Yes');
        Observer.Expect('nextShown', '40');
        Observer.Expect('nextLog', '5:R40;R40;X40;C40;X40');
        Observer.Expect('nextValExtCalc', 'x40');
        Observer.Expect('nextValLogExtCalc', '0:');
        Observer.Expect('first', 'Yes');
        Observer.Expect('firstShown', '1');
        Observer.Expect('firstLog', '5:R1;R1;X1;C1;X1');
        Observer.Expect('firstValExtCalc', 'x1');
        Observer.Expect('firstValLogExtCalc', '0:');
        Observer.Verify();
    end;



    [Test]
    procedure ExtBase_OpenView_41Rows()
    // CLAIM: 41 rows: OpenView() reads 45 entries; Last() Yes, row 41, 47 row trigger entries; Previous() Yes, row 40, 5 row trigger entries; Next() Yes, row 41, 5 row trigger entries; First() Yes, row 1, 5 row trigger entries
    var
        P: TestPage "LLR Ext Base";
    begin
        Initialize(41);
        P.OpenView();
        Observer.Observe('open', Log.Take());
        Observer.Observe('last', Format(P.Last()));
        Observer.Observe('lastShown', P.Id.Value());
        Observer.Observe('lastLog', Log.Take());
        Observer.Observe('lastValExtCalc', P.ExtCalc.Value());
        Observer.Observe('lastValLogExtCalc', Log.Take());
        Observer.Observe('prev', Format(P.Previous()));
        Observer.Observe('prevShown', P.Id.Value());
        Observer.Observe('prevLog', Log.Take());
        Observer.Observe('prevValExtCalc', P.ExtCalc.Value());
        Observer.Observe('prevValLogExtCalc', Log.Take());
        Observer.Observe('next', Format(P.Next()));
        Observer.Observe('nextShown', P.Id.Value());
        Observer.Observe('nextLog', Log.Take());
        Observer.Observe('nextValExtCalc', P.ExtCalc.Value());
        Observer.Observe('nextValLogExtCalc', Log.Take());
        Observer.Observe('first', Format(P.First()));
        Observer.Observe('firstShown', P.Id.Value());
        Observer.Observe('firstLog', Log.Take());
        Observer.Observe('firstValExtCalc', P.ExtCalc.Value());
        Observer.Observe('firstValLogExtCalc', Log.Take());
        P.Close();
        Observer.Expect('open', '45:R1;X1;R2;X2;R3;X3;R4;X4;R5;X5;R6;X6;R7;X7;R8;X8;R9;X9;R10;X10;R11;X11;R12;X12;R13;X13;R14;X14;R15;X15;R16;X16;R17;X17;R18;X18;R19;X19;R20;X20;R1;R1;X1;C1;X1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('lastShown', '41');
        Observer.Expect('lastLog', '47:R20;R21;X21;R22;X22;R23;X23;R24;X24;R25;X25;R26;X26;R27;X27;R28;X28;R29;X29;R30;X30;R31;X31;R32;X32;R33;X33;R34;X34;R35;X35;R36;X36;R37;X37;R38;X38;R39;X39;R40;X40;R41;X41;R41;X41;C41;X41');
        Observer.Expect('lastValExtCalc', 'x41');
        Observer.Expect('lastValLogExtCalc', '0:');
        Observer.Expect('prev', 'Yes');
        Observer.Expect('prevShown', '40');
        Observer.Expect('prevLog', '5:R40;R40;X40;C40;X40');
        Observer.Expect('prevValExtCalc', 'x40');
        Observer.Expect('prevValLogExtCalc', '0:');
        Observer.Expect('next', 'Yes');
        Observer.Expect('nextShown', '41');
        Observer.Expect('nextLog', '5:R41;R41;X41;C41;X41');
        Observer.Expect('nextValExtCalc', 'x41');
        Observer.Expect('nextValLogExtCalc', '0:');
        Observer.Expect('first', 'Yes');
        Observer.Expect('firstShown', '1');
        Observer.Expect('firstLog', '5:R1;R1;X1;C1;X1');
        Observer.Expect('firstValExtCalc', 'x1');
        Observer.Expect('firstValLogExtCalc', '0:');
        Observer.Verify();
    end;



    [Test]
    procedure ExtBase_OpenView_60Rows()
    // CLAIM: 60 rows: OpenView() reads 45 entries; Last() Yes, row 60, 85 row trigger entries; Previous() Yes, row 59, 5 row trigger entries; Next() Yes, row 60, 5 row trigger entries; First() Yes, row 1, 5 row trigger entries
    var
        P: TestPage "LLR Ext Base";
    begin
        Initialize(60);
        P.OpenView();
        Observer.Observe('open', Log.Take());
        Observer.Observe('last', Format(P.Last()));
        Observer.Observe('lastShown', P.Id.Value());
        Observer.Observe('lastLog', Log.Take());
        Observer.Observe('lastValExtCalc', P.ExtCalc.Value());
        Observer.Observe('lastValLogExtCalc', Log.Take());
        Observer.Observe('prev', Format(P.Previous()));
        Observer.Observe('prevShown', P.Id.Value());
        Observer.Observe('prevLog', Log.Take());
        Observer.Observe('prevValExtCalc', P.ExtCalc.Value());
        Observer.Observe('prevValLogExtCalc', Log.Take());
        Observer.Observe('next', Format(P.Next()));
        Observer.Observe('nextShown', P.Id.Value());
        Observer.Observe('nextLog', Log.Take());
        Observer.Observe('nextValExtCalc', P.ExtCalc.Value());
        Observer.Observe('nextValLogExtCalc', Log.Take());
        Observer.Observe('first', Format(P.First()));
        Observer.Observe('firstShown', P.Id.Value());
        Observer.Observe('firstLog', Log.Take());
        Observer.Observe('firstValExtCalc', P.ExtCalc.Value());
        Observer.Observe('firstValLogExtCalc', Log.Take());
        P.Close();
        Observer.Expect('open', '45:R1;X1;R2;X2;R3;X3;R4;X4;R5;X5;R6;X6;R7;X7;R8;X8;R9;X9;R10;X10;R11;X11;R12;X12;R13;X13;R14;X14;R15;X15;R16;X16;R17;X17;R18;X18;R19;X19;R20;X20;R1;R1;X1;C1;X1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('lastShown', '60');
        Observer.Expect('lastLog', '85:R20;R21;X21;R22;X22;R23;X23;R24;X24;R25;X25;R26;X26;R27;X27;R28;X28;R29;X29;R30;X30;R31;X31;R32;X32;R33;X33;R34;X34;R35;X35;R36;X36;R37;X37;R38;X38;R39;X39;R40;X40;R41;X41;R42;X42;R43;X43;R44;X44;R45;X45;R46;X46;R47;X47;R48;X48;R49;X49;R50;X50;R51;X51;R52;X52;R53;X53;R54;X54;R55;X55;R56;X56;R57;X57;R58;X58;R59;X59;R60;X60;R60;X60;C60;X60');
        Observer.Expect('lastValExtCalc', 'x60');
        Observer.Expect('lastValLogExtCalc', '0:');
        Observer.Expect('prev', 'Yes');
        Observer.Expect('prevShown', '59');
        Observer.Expect('prevLog', '5:R59;R59;X59;C59;X59');
        Observer.Expect('prevValExtCalc', 'x59');
        Observer.Expect('prevValLogExtCalc', '0:');
        Observer.Expect('next', 'Yes');
        Observer.Expect('nextShown', '60');
        Observer.Expect('nextLog', '5:R60;R60;X60;C60;X60');
        Observer.Expect('nextValExtCalc', 'x60');
        Observer.Expect('nextValLogExtCalc', '0:');
        Observer.Expect('first', 'Yes');
        Observer.Expect('firstShown', '1');
        Observer.Expect('firstLog', '5:R1;R1;X1;C1;X1');
        Observer.Expect('firstValExtCalc', 'x1');
        Observer.Expect('firstValLogExtCalc', '0:');
        Observer.Verify();
    end;



    [Test]
    procedure Edit_OpenEdit_20Rows()
    // CLAIM: 20 rows: OpenEdit() reads 23 entries; Last() Yes, row 20, 4 row trigger entries; Previous() Yes, row 19, 3 row trigger entries; Next() Yes, row 20, 3 row trigger entries; First() Yes, row 1, 3 row trigger entries
    var
        P: TestPage "LLR Edit";
    begin
        Initialize(20);
        P.OpenEdit();
        Observer.Observe('open', Log.Take());
        Observer.Observe('last', Format(P.Last()));
        Observer.Observe('lastShown', P.Id.Value());
        Observer.Observe('lastLog', Log.Take());
        Observer.Observe('prev', Format(P.Previous()));
        Observer.Observe('prevShown', P.Id.Value());
        Observer.Observe('prevLog', Log.Take());
        Observer.Observe('next', Format(P.Next()));
        Observer.Observe('nextShown', P.Id.Value());
        Observer.Observe('nextLog', Log.Take());
        Observer.Observe('first', Format(P.First()));
        Observer.Observe('firstShown', P.Id.Value());
        Observer.Observe('firstLog', Log.Take());
        P.Close();
        Observer.Expect('open', '23:R1;R2;R3;R4;R5;R6;R7;R8;R9;R10;R11;R12;R13;R14;R15;R16;R17;R18;R19;R20;R1;R1;C1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('lastShown', '20');
        Observer.Expect('lastLog', '4:C0;R20;R20;C20');
        Observer.Expect('prev', 'Yes');
        Observer.Expect('prevShown', '19');
        Observer.Expect('prevLog', '3:R19;R19;C19');
        Observer.Expect('next', 'Yes');
        Observer.Expect('nextShown', '20');
        Observer.Expect('nextLog', '3:R20;R20;C20');
        Observer.Expect('first', 'Yes');
        Observer.Expect('firstShown', '1');
        Observer.Expect('firstLog', '3:R1;R1;C1');
        Observer.Verify();
    end;



    [Test]
    procedure Edit_OpenEdit_21Rows()
    // CLAIM: 21 rows: OpenEdit() reads 23 entries; Last() Yes, row 21, 6 row trigger entries; Previous() Yes, row 20, 3 row trigger entries; Next() Yes, row 21, 3 row trigger entries; First() Yes, row 1, 3 row trigger entries
    var
        P: TestPage "LLR Edit";
    begin
        Initialize(21);
        P.OpenEdit();
        Observer.Observe('open', Log.Take());
        Observer.Observe('last', Format(P.Last()));
        Observer.Observe('lastShown', P.Id.Value());
        Observer.Observe('lastLog', Log.Take());
        Observer.Observe('prev', Format(P.Previous()));
        Observer.Observe('prevShown', P.Id.Value());
        Observer.Observe('prevLog', Log.Take());
        Observer.Observe('next', Format(P.Next()));
        Observer.Observe('nextShown', P.Id.Value());
        Observer.Observe('nextLog', Log.Take());
        Observer.Observe('first', Format(P.First()));
        Observer.Observe('firstShown', P.Id.Value());
        Observer.Observe('firstLog', Log.Take());
        P.Close();
        Observer.Expect('open', '23:R1;R2;R3;R4;R5;R6;R7;R8;R9;R10;R11;R12;R13;R14;R15;R16;R17;R18;R19;R20;R1;R1;C1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('lastShown', '21');
        Observer.Expect('lastLog', '6:R20;R21;C0;R21;R21;C21');
        Observer.Expect('prev', 'Yes');
        Observer.Expect('prevShown', '20');
        Observer.Expect('prevLog', '3:R20;R20;C20');
        Observer.Expect('next', 'Yes');
        Observer.Expect('nextShown', '21');
        Observer.Expect('nextLog', '3:R21;R21;C21');
        Observer.Expect('first', 'Yes');
        Observer.Expect('firstShown', '1');
        Observer.Expect('firstLog', '3:R1;R1;C1');
        Observer.Verify();
    end;



    [Test]
    procedure Edit_OpenEdit_30Rows()
    // CLAIM: 30 rows: OpenEdit() reads 23 entries; Last() Yes, row 30, 15 row trigger entries; Previous() Yes, row 29, 3 row trigger entries; Next() Yes, row 30, 3 row trigger entries; First() Yes, row 1, 3 row trigger entries
    var
        P: TestPage "LLR Edit";
    begin
        Initialize(30);
        P.OpenEdit();
        Observer.Observe('open', Log.Take());
        Observer.Observe('last', Format(P.Last()));
        Observer.Observe('lastShown', P.Id.Value());
        Observer.Observe('lastLog', Log.Take());
        Observer.Observe('prev', Format(P.Previous()));
        Observer.Observe('prevShown', P.Id.Value());
        Observer.Observe('prevLog', Log.Take());
        Observer.Observe('next', Format(P.Next()));
        Observer.Observe('nextShown', P.Id.Value());
        Observer.Observe('nextLog', Log.Take());
        Observer.Observe('first', Format(P.First()));
        Observer.Observe('firstShown', P.Id.Value());
        Observer.Observe('firstLog', Log.Take());
        P.Close();
        Observer.Expect('open', '23:R1;R2;R3;R4;R5;R6;R7;R8;R9;R10;R11;R12;R13;R14;R15;R16;R17;R18;R19;R20;R1;R1;C1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('lastShown', '30');
        Observer.Expect('lastLog', '15:R20;R21;R22;R23;R24;R25;R26;R27;R28;R29;R30;C0;R30;R30;C30');
        Observer.Expect('prev', 'Yes');
        Observer.Expect('prevShown', '29');
        Observer.Expect('prevLog', '3:R29;R29;C29');
        Observer.Expect('next', 'Yes');
        Observer.Expect('nextShown', '30');
        Observer.Expect('nextLog', '3:R30;R30;C30');
        Observer.Expect('first', 'Yes');
        Observer.Expect('firstShown', '1');
        Observer.Expect('firstLog', '3:R1;R1;C1');
        Observer.Verify();
    end;



    [Test]
    procedure Edit_OpenEdit_39Rows()
    // CLAIM: 39 rows: OpenEdit() reads 23 entries; Last() Yes, row 39, 24 row trigger entries; Previous() Yes, row 38, 3 row trigger entries; Next() Yes, row 39, 3 row trigger entries; First() Yes, row 1, 3 row trigger entries
    var
        P: TestPage "LLR Edit";
    begin
        Initialize(39);
        P.OpenEdit();
        Observer.Observe('open', Log.Take());
        Observer.Observe('last', Format(P.Last()));
        Observer.Observe('lastShown', P.Id.Value());
        Observer.Observe('lastLog', Log.Take());
        Observer.Observe('prev', Format(P.Previous()));
        Observer.Observe('prevShown', P.Id.Value());
        Observer.Observe('prevLog', Log.Take());
        Observer.Observe('next', Format(P.Next()));
        Observer.Observe('nextShown', P.Id.Value());
        Observer.Observe('nextLog', Log.Take());
        Observer.Observe('first', Format(P.First()));
        Observer.Observe('firstShown', P.Id.Value());
        Observer.Observe('firstLog', Log.Take());
        P.Close();
        Observer.Expect('open', '23:R1;R2;R3;R4;R5;R6;R7;R8;R9;R10;R11;R12;R13;R14;R15;R16;R17;R18;R19;R20;R1;R1;C1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('lastShown', '39');
        Observer.Expect('lastLog', '24:R20;R21;R22;R23;R24;R25;R26;R27;R28;R29;R30;R31;R32;R33;R34;R35;R36;R37;R38;R39;C0;R39;R39;C39');
        Observer.Expect('prev', 'Yes');
        Observer.Expect('prevShown', '38');
        Observer.Expect('prevLog', '3:R38;R38;C38');
        Observer.Expect('next', 'Yes');
        Observer.Expect('nextShown', '39');
        Observer.Expect('nextLog', '3:R39;R39;C39');
        Observer.Expect('first', 'Yes');
        Observer.Expect('firstShown', '1');
        Observer.Expect('firstLog', '3:R1;R1;C1');
        Observer.Verify();
    end;



    [Test]
    procedure Edit_OpenEdit_40Rows()
    // CLAIM: 40 rows: OpenEdit() reads 23 entries; Last() Yes, row 40, 25 row trigger entries; Previous() Yes, row 39, 3 row trigger entries; Next() Yes, row 40, 3 row trigger entries; First() Yes, row 1, 3 row trigger entries
    var
        P: TestPage "LLR Edit";
    begin
        Initialize(40);
        P.OpenEdit();
        Observer.Observe('open', Log.Take());
        Observer.Observe('last', Format(P.Last()));
        Observer.Observe('lastShown', P.Id.Value());
        Observer.Observe('lastLog', Log.Take());
        Observer.Observe('prev', Format(P.Previous()));
        Observer.Observe('prevShown', P.Id.Value());
        Observer.Observe('prevLog', Log.Take());
        Observer.Observe('next', Format(P.Next()));
        Observer.Observe('nextShown', P.Id.Value());
        Observer.Observe('nextLog', Log.Take());
        Observer.Observe('first', Format(P.First()));
        Observer.Observe('firstShown', P.Id.Value());
        Observer.Observe('firstLog', Log.Take());
        P.Close();
        Observer.Expect('open', '23:R1;R2;R3;R4;R5;R6;R7;R8;R9;R10;R11;R12;R13;R14;R15;R16;R17;R18;R19;R20;R1;R1;C1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('lastShown', '40');
        Observer.Expect('lastLog', '25:R20;R21;R22;R23;R24;R25;R26;R27;R28;R29;R30;R31;R32;R33;R34;R35;R36;R37;R38;R39;R40;C0;R40;R40;C40');
        Observer.Expect('prev', 'Yes');
        Observer.Expect('prevShown', '39');
        Observer.Expect('prevLog', '3:R39;R39;C39');
        Observer.Expect('next', 'Yes');
        Observer.Expect('nextShown', '40');
        Observer.Expect('nextLog', '3:R40;R40;C40');
        Observer.Expect('first', 'Yes');
        Observer.Expect('firstShown', '1');
        Observer.Expect('firstLog', '3:R1;R1;C1');
        Observer.Verify();
    end;



    [Test]
    procedure Edit_OpenEdit_41Rows()
    // CLAIM: 41 rows: OpenEdit() reads 23 entries; Last() Yes, row 41, 26 row trigger entries; Previous() Yes, row 40, 3 row trigger entries; Next() Yes, row 41, 3 row trigger entries; First() Yes, row 1, 3 row trigger entries
    var
        P: TestPage "LLR Edit";
    begin
        Initialize(41);
        P.OpenEdit();
        Observer.Observe('open', Log.Take());
        Observer.Observe('last', Format(P.Last()));
        Observer.Observe('lastShown', P.Id.Value());
        Observer.Observe('lastLog', Log.Take());
        Observer.Observe('prev', Format(P.Previous()));
        Observer.Observe('prevShown', P.Id.Value());
        Observer.Observe('prevLog', Log.Take());
        Observer.Observe('next', Format(P.Next()));
        Observer.Observe('nextShown', P.Id.Value());
        Observer.Observe('nextLog', Log.Take());
        Observer.Observe('first', Format(P.First()));
        Observer.Observe('firstShown', P.Id.Value());
        Observer.Observe('firstLog', Log.Take());
        P.Close();
        Observer.Expect('open', '23:R1;R2;R3;R4;R5;R6;R7;R8;R9;R10;R11;R12;R13;R14;R15;R16;R17;R18;R19;R20;R1;R1;C1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('lastShown', '41');
        Observer.Expect('lastLog', '26:R20;R21;R22;R23;R24;R25;R26;R27;R28;R29;R30;R31;R32;R33;R34;R35;R36;R37;R38;R39;R40;R41;C0;R41;R41;C41');
        Observer.Expect('prev', 'Yes');
        Observer.Expect('prevShown', '40');
        Observer.Expect('prevLog', '3:R40;R40;C40');
        Observer.Expect('next', 'Yes');
        Observer.Expect('nextShown', '41');
        Observer.Expect('nextLog', '3:R41;R41;C41');
        Observer.Expect('first', 'Yes');
        Observer.Expect('firstShown', '1');
        Observer.Expect('firstLog', '3:R1;R1;C1');
        Observer.Verify();
    end;



    [Test]
    procedure EditNoC_OpenEdit_20Rows()
    // CLAIM: 20 rows: OpenEdit() reads 21 entries; Last() Yes, row 20, 0 row trigger entries; Previous() Yes, row 19, 0 row trigger entries; Next() Yes, row 20, 0 row trigger entries; First() Yes, row 1, 0 row trigger entries
    var
        P: TestPage "LLR Edit NoC";
    begin
        Initialize(20);
        P.OpenEdit();
        Observer.Observe('open', Log.Take());
        Observer.Observe('last', Format(P.Last()));
        Observer.Observe('lastShown', P.Id.Value());
        Observer.Observe('lastLog', Log.Take());
        Observer.Observe('prev', Format(P.Previous()));
        Observer.Observe('prevShown', P.Id.Value());
        Observer.Observe('prevLog', Log.Take());
        Observer.Observe('next', Format(P.Next()));
        Observer.Observe('nextShown', P.Id.Value());
        Observer.Observe('nextLog', Log.Take());
        Observer.Observe('first', Format(P.First()));
        Observer.Observe('firstShown', P.Id.Value());
        Observer.Observe('firstLog', Log.Take());
        P.Close();
        Observer.Expect('open', '21:R1;R2;R3;R4;R5;R6;R7;R8;R9;R10;R11;R12;R13;R14;R15;R16;R17;R18;R19;R20;R1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('lastShown', '20');
        Observer.Expect('lastLog', '0:');
        Observer.Expect('prev', 'Yes');
        Observer.Expect('prevShown', '19');
        Observer.Expect('prevLog', '0:');
        Observer.Expect('next', 'Yes');
        Observer.Expect('nextShown', '20');
        Observer.Expect('nextLog', '0:');
        Observer.Expect('first', 'Yes');
        Observer.Expect('firstShown', '1');
        Observer.Expect('firstLog', '0:');
        Observer.Verify();
    end;



    [Test]
    procedure EditNoC_OpenEdit_21Rows()
    // CLAIM: 21 rows: OpenEdit() reads 21 entries; Last() Yes, row 21, 2 row trigger entries; Previous() Yes, row 20, 0 row trigger entries; Next() Yes, row 21, 0 row trigger entries; First() Yes, row 1, 0 row trigger entries
    var
        P: TestPage "LLR Edit NoC";
    begin
        Initialize(21);
        P.OpenEdit();
        Observer.Observe('open', Log.Take());
        Observer.Observe('last', Format(P.Last()));
        Observer.Observe('lastShown', P.Id.Value());
        Observer.Observe('lastLog', Log.Take());
        Observer.Observe('prev', Format(P.Previous()));
        Observer.Observe('prevShown', P.Id.Value());
        Observer.Observe('prevLog', Log.Take());
        Observer.Observe('next', Format(P.Next()));
        Observer.Observe('nextShown', P.Id.Value());
        Observer.Observe('nextLog', Log.Take());
        Observer.Observe('first', Format(P.First()));
        Observer.Observe('firstShown', P.Id.Value());
        Observer.Observe('firstLog', Log.Take());
        P.Close();
        Observer.Expect('open', '21:R1;R2;R3;R4;R5;R6;R7;R8;R9;R10;R11;R12;R13;R14;R15;R16;R17;R18;R19;R20;R1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('lastShown', '21');
        Observer.Expect('lastLog', '2:R20;R21');
        Observer.Expect('prev', 'Yes');
        Observer.Expect('prevShown', '20');
        Observer.Expect('prevLog', '0:');
        Observer.Expect('next', 'Yes');
        Observer.Expect('nextShown', '21');
        Observer.Expect('nextLog', '0:');
        Observer.Expect('first', 'Yes');
        Observer.Expect('firstShown', '1');
        Observer.Expect('firstLog', '0:');
        Observer.Verify();
    end;



    [Test]
    procedure EditNoC_OpenEdit_30Rows()
    // CLAIM: 30 rows: OpenEdit() reads 21 entries; Last() Yes, row 30, 11 row trigger entries; Previous() Yes, row 29, 0 row trigger entries; Next() Yes, row 30, 0 row trigger entries; First() Yes, row 1, 0 row trigger entries
    var
        P: TestPage "LLR Edit NoC";
    begin
        Initialize(30);
        P.OpenEdit();
        Observer.Observe('open', Log.Take());
        Observer.Observe('last', Format(P.Last()));
        Observer.Observe('lastShown', P.Id.Value());
        Observer.Observe('lastLog', Log.Take());
        Observer.Observe('prev', Format(P.Previous()));
        Observer.Observe('prevShown', P.Id.Value());
        Observer.Observe('prevLog', Log.Take());
        Observer.Observe('next', Format(P.Next()));
        Observer.Observe('nextShown', P.Id.Value());
        Observer.Observe('nextLog', Log.Take());
        Observer.Observe('first', Format(P.First()));
        Observer.Observe('firstShown', P.Id.Value());
        Observer.Observe('firstLog', Log.Take());
        P.Close();
        Observer.Expect('open', '21:R1;R2;R3;R4;R5;R6;R7;R8;R9;R10;R11;R12;R13;R14;R15;R16;R17;R18;R19;R20;R1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('lastShown', '30');
        Observer.Expect('lastLog', '11:R20;R21;R22;R23;R24;R25;R26;R27;R28;R29;R30');
        Observer.Expect('prev', 'Yes');
        Observer.Expect('prevShown', '29');
        Observer.Expect('prevLog', '0:');
        Observer.Expect('next', 'Yes');
        Observer.Expect('nextShown', '30');
        Observer.Expect('nextLog', '0:');
        Observer.Expect('first', 'Yes');
        Observer.Expect('firstShown', '1');
        Observer.Expect('firstLog', '0:');
        Observer.Verify();
    end;



    [Test]
    procedure EditNoC_OpenEdit_39Rows()
    // CLAIM: 39 rows: OpenEdit() reads 21 entries; Last() Yes, row 39, 20 row trigger entries; Previous() Yes, row 38, 0 row trigger entries; Next() Yes, row 39, 0 row trigger entries; First() Yes, row 1, 0 row trigger entries
    var
        P: TestPage "LLR Edit NoC";
    begin
        Initialize(39);
        P.OpenEdit();
        Observer.Observe('open', Log.Take());
        Observer.Observe('last', Format(P.Last()));
        Observer.Observe('lastShown', P.Id.Value());
        Observer.Observe('lastLog', Log.Take());
        Observer.Observe('prev', Format(P.Previous()));
        Observer.Observe('prevShown', P.Id.Value());
        Observer.Observe('prevLog', Log.Take());
        Observer.Observe('next', Format(P.Next()));
        Observer.Observe('nextShown', P.Id.Value());
        Observer.Observe('nextLog', Log.Take());
        Observer.Observe('first', Format(P.First()));
        Observer.Observe('firstShown', P.Id.Value());
        Observer.Observe('firstLog', Log.Take());
        P.Close();
        Observer.Expect('open', '21:R1;R2;R3;R4;R5;R6;R7;R8;R9;R10;R11;R12;R13;R14;R15;R16;R17;R18;R19;R20;R1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('lastShown', '39');
        Observer.Expect('lastLog', '20:R20;R21;R22;R23;R24;R25;R26;R27;R28;R29;R30;R31;R32;R33;R34;R35;R36;R37;R38;R39');
        Observer.Expect('prev', 'Yes');
        Observer.Expect('prevShown', '38');
        Observer.Expect('prevLog', '0:');
        Observer.Expect('next', 'Yes');
        Observer.Expect('nextShown', '39');
        Observer.Expect('nextLog', '0:');
        Observer.Expect('first', 'Yes');
        Observer.Expect('firstShown', '1');
        Observer.Expect('firstLog', '0:');
        Observer.Verify();
    end;



    [Test]
    procedure EditNoC_OpenEdit_40Rows()
    // CLAIM: 40 rows: OpenEdit() reads 21 entries; Last() Yes, row 40, 21 row trigger entries; Previous() Yes, row 39, 0 row trigger entries; Next() Yes, row 40, 0 row trigger entries; First() Yes, row 1, 0 row trigger entries
    var
        P: TestPage "LLR Edit NoC";
    begin
        Initialize(40);
        P.OpenEdit();
        Observer.Observe('open', Log.Take());
        Observer.Observe('last', Format(P.Last()));
        Observer.Observe('lastShown', P.Id.Value());
        Observer.Observe('lastLog', Log.Take());
        Observer.Observe('prev', Format(P.Previous()));
        Observer.Observe('prevShown', P.Id.Value());
        Observer.Observe('prevLog', Log.Take());
        Observer.Observe('next', Format(P.Next()));
        Observer.Observe('nextShown', P.Id.Value());
        Observer.Observe('nextLog', Log.Take());
        Observer.Observe('first', Format(P.First()));
        Observer.Observe('firstShown', P.Id.Value());
        Observer.Observe('firstLog', Log.Take());
        P.Close();
        Observer.Expect('open', '21:R1;R2;R3;R4;R5;R6;R7;R8;R9;R10;R11;R12;R13;R14;R15;R16;R17;R18;R19;R20;R1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('lastShown', '40');
        Observer.Expect('lastLog', '21:R20;R21;R22;R23;R24;R25;R26;R27;R28;R29;R30;R31;R32;R33;R34;R35;R36;R37;R38;R39;R40');
        Observer.Expect('prev', 'Yes');
        Observer.Expect('prevShown', '39');
        Observer.Expect('prevLog', '0:');
        Observer.Expect('next', 'Yes');
        Observer.Expect('nextShown', '40');
        Observer.Expect('nextLog', '0:');
        Observer.Expect('first', 'Yes');
        Observer.Expect('firstShown', '1');
        Observer.Expect('firstLog', '0:');
        Observer.Verify();
    end;



    [Test]
    procedure EditNoC_OpenEdit_41Rows()
    // CLAIM: 41 rows: OpenEdit() reads 21 entries; Last() Yes, row 41, 22 row trigger entries; Previous() Yes, row 40, 0 row trigger entries; Next() Yes, row 41, 0 row trigger entries; First() Yes, row 1, 0 row trigger entries
    var
        P: TestPage "LLR Edit NoC";
    begin
        Initialize(41);
        P.OpenEdit();
        Observer.Observe('open', Log.Take());
        Observer.Observe('last', Format(P.Last()));
        Observer.Observe('lastShown', P.Id.Value());
        Observer.Observe('lastLog', Log.Take());
        Observer.Observe('prev', Format(P.Previous()));
        Observer.Observe('prevShown', P.Id.Value());
        Observer.Observe('prevLog', Log.Take());
        Observer.Observe('next', Format(P.Next()));
        Observer.Observe('nextShown', P.Id.Value());
        Observer.Observe('nextLog', Log.Take());
        Observer.Observe('first', Format(P.First()));
        Observer.Observe('firstShown', P.Id.Value());
        Observer.Observe('firstLog', Log.Take());
        P.Close();
        Observer.Expect('open', '21:R1;R2;R3;R4;R5;R6;R7;R8;R9;R10;R11;R12;R13;R14;R15;R16;R17;R18;R19;R20;R1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('lastShown', '41');
        Observer.Expect('lastLog', '22:R20;R21;R22;R23;R24;R25;R26;R27;R28;R29;R30;R31;R32;R33;R34;R35;R36;R37;R38;R39;R40;R41');
        Observer.Expect('prev', 'Yes');
        Observer.Expect('prevShown', '40');
        Observer.Expect('prevLog', '0:');
        Observer.Expect('next', 'Yes');
        Observer.Expect('nextShown', '41');
        Observer.Expect('nextLog', '0:');
        Observer.Expect('first', 'Yes');
        Observer.Expect('firstShown', '1');
        Observer.Expect('firstLog', '0:');
        Observer.Verify();
    end;



    [Test]
    procedure FnEdit_OpenEdit_20Rows()
    // CLAIM: 20 rows: OpenEdit() reads 45 entries; Last() Yes, row 20, 8 row trigger entries; Previous() Yes, row 19, 5 row trigger entries; Next() Yes, row 20, 5 row trigger entries; First() Yes, row 1, 5 row trigger entries
    var
        P: TestPage "LLR Fn Edit";
    begin
        Initialize(20);
        P.OpenEdit();
        Observer.Observe('open', Log.Take());
        Observer.Observe('last', Format(P.Last()));
        Observer.Observe('lastShown', P.Id.Value());
        Observer.Observe('lastLog', Log.Take());
        Observer.Observe('lastValCalcCol', P.CalcCol.Value());
        Observer.Observe('lastValLogCalcCol', Log.Take());
        Observer.Observe('prev', Format(P.Previous()));
        Observer.Observe('prevShown', P.Id.Value());
        Observer.Observe('prevLog', Log.Take());
        Observer.Observe('prevValCalcCol', P.CalcCol.Value());
        Observer.Observe('prevValLogCalcCol', Log.Take());
        Observer.Observe('next', Format(P.Next()));
        Observer.Observe('nextShown', P.Id.Value());
        Observer.Observe('nextLog', Log.Take());
        Observer.Observe('nextValCalcCol', P.CalcCol.Value());
        Observer.Observe('nextValLogCalcCol', Log.Take());
        Observer.Observe('first', Format(P.First()));
        Observer.Observe('firstShown', P.Id.Value());
        Observer.Observe('firstLog', Log.Take());
        Observer.Observe('firstValCalcCol', P.CalcCol.Value());
        Observer.Observe('firstValLogCalcCol', Log.Take());
        P.Close();
        Observer.Expect('open', '45:R1;F1;R2;F2;R3;F3;R4;F4;R5;F5;R6;F6;R7;F7;R8;F8;R9;F9;R10;F10;R11;F11;R12;F12;R13;F13;R14;F14;R15;F15;R16;F16;R17;F17;R18;F18;R19;F19;R20;F20;R1;R1;F1;C1;F1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('lastShown', '20');
        Observer.Expect('lastLog', '8:F0;C0;F0;R20;R20;F20;C20;F20');
        Observer.Expect('lastValCalcCol', 'v20');
        Observer.Expect('lastValLogCalcCol', '0:');
        Observer.Expect('prev', 'Yes');
        Observer.Expect('prevShown', '19');
        Observer.Expect('prevLog', '5:R19;R19;F19;C19;F19');
        Observer.Expect('prevValCalcCol', 'v19');
        Observer.Expect('prevValLogCalcCol', '0:');
        Observer.Expect('next', 'Yes');
        Observer.Expect('nextShown', '20');
        Observer.Expect('nextLog', '5:R20;R20;F20;C20;F20');
        Observer.Expect('nextValCalcCol', 'v20');
        Observer.Expect('nextValLogCalcCol', '0:');
        Observer.Expect('first', 'Yes');
        Observer.Expect('firstShown', '1');
        Observer.Expect('firstLog', '5:R1;R1;F1;C1;F1');
        Observer.Expect('firstValCalcCol', 'v1');
        Observer.Expect('firstValLogCalcCol', '0:');
        Observer.Verify();
    end;



    [Test]
    procedure FnEdit_OpenEdit_21Rows()
    // CLAIM: 21 rows: OpenEdit() reads 45 entries; Last() Yes, row 21, 11 row trigger entries; Previous() Yes, row 20, 5 row trigger entries; Next() Yes, row 21, 5 row trigger entries; First() Yes, row 1, 5 row trigger entries
    var
        P: TestPage "LLR Fn Edit";
    begin
        Initialize(21);
        P.OpenEdit();
        Observer.Observe('open', Log.Take());
        Observer.Observe('last', Format(P.Last()));
        Observer.Observe('lastShown', P.Id.Value());
        Observer.Observe('lastLog', Log.Take());
        Observer.Observe('lastValCalcCol', P.CalcCol.Value());
        Observer.Observe('lastValLogCalcCol', Log.Take());
        Observer.Observe('prev', Format(P.Previous()));
        Observer.Observe('prevShown', P.Id.Value());
        Observer.Observe('prevLog', Log.Take());
        Observer.Observe('prevValCalcCol', P.CalcCol.Value());
        Observer.Observe('prevValLogCalcCol', Log.Take());
        Observer.Observe('next', Format(P.Next()));
        Observer.Observe('nextShown', P.Id.Value());
        Observer.Observe('nextLog', Log.Take());
        Observer.Observe('nextValCalcCol', P.CalcCol.Value());
        Observer.Observe('nextValLogCalcCol', Log.Take());
        Observer.Observe('first', Format(P.First()));
        Observer.Observe('firstShown', P.Id.Value());
        Observer.Observe('firstLog', Log.Take());
        Observer.Observe('firstValCalcCol', P.CalcCol.Value());
        Observer.Observe('firstValLogCalcCol', Log.Take());
        P.Close();
        Observer.Expect('open', '45:R1;F1;R2;F2;R3;F3;R4;F4;R5;F5;R6;F6;R7;F7;R8;F8;R9;F9;R10;F10;R11;F11;R12;F12;R13;F13;R14;F14;R15;F15;R16;F16;R17;F17;R18;F18;R19;F19;R20;F20;R1;R1;F1;C1;F1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('lastShown', '21');
        Observer.Expect('lastLog', '11:R20;R21;F21;F0;C0;F0;R21;R21;F21;C21;F21');
        Observer.Expect('lastValCalcCol', 'v21');
        Observer.Expect('lastValLogCalcCol', '0:');
        Observer.Expect('prev', 'Yes');
        Observer.Expect('prevShown', '20');
        Observer.Expect('prevLog', '5:R20;R20;F20;C20;F20');
        Observer.Expect('prevValCalcCol', 'v20');
        Observer.Expect('prevValLogCalcCol', '0:');
        Observer.Expect('next', 'Yes');
        Observer.Expect('nextShown', '21');
        Observer.Expect('nextLog', '5:R21;R21;F21;C21;F21');
        Observer.Expect('nextValCalcCol', 'v21');
        Observer.Expect('nextValLogCalcCol', '0:');
        Observer.Expect('first', 'Yes');
        Observer.Expect('firstShown', '1');
        Observer.Expect('firstLog', '5:R1;R1;F1;C1;F1');
        Observer.Expect('firstValCalcCol', 'v1');
        Observer.Expect('firstValLogCalcCol', '0:');
        Observer.Verify();
    end;



    [Test]
    procedure FnEdit_OpenEdit_30Rows()
    // CLAIM: 30 rows: OpenEdit() reads 45 entries; Last() Yes, row 30, 29 row trigger entries; Previous() Yes, row 29, 5 row trigger entries; Next() Yes, row 30, 5 row trigger entries; First() Yes, row 1, 5 row trigger entries
    var
        P: TestPage "LLR Fn Edit";
    begin
        Initialize(30);
        P.OpenEdit();
        Observer.Observe('open', Log.Take());
        Observer.Observe('last', Format(P.Last()));
        Observer.Observe('lastShown', P.Id.Value());
        Observer.Observe('lastLog', Log.Take());
        Observer.Observe('lastValCalcCol', P.CalcCol.Value());
        Observer.Observe('lastValLogCalcCol', Log.Take());
        Observer.Observe('prev', Format(P.Previous()));
        Observer.Observe('prevShown', P.Id.Value());
        Observer.Observe('prevLog', Log.Take());
        Observer.Observe('prevValCalcCol', P.CalcCol.Value());
        Observer.Observe('prevValLogCalcCol', Log.Take());
        Observer.Observe('next', Format(P.Next()));
        Observer.Observe('nextShown', P.Id.Value());
        Observer.Observe('nextLog', Log.Take());
        Observer.Observe('nextValCalcCol', P.CalcCol.Value());
        Observer.Observe('nextValLogCalcCol', Log.Take());
        Observer.Observe('first', Format(P.First()));
        Observer.Observe('firstShown', P.Id.Value());
        Observer.Observe('firstLog', Log.Take());
        Observer.Observe('firstValCalcCol', P.CalcCol.Value());
        Observer.Observe('firstValLogCalcCol', Log.Take());
        P.Close();
        Observer.Expect('open', '45:R1;F1;R2;F2;R3;F3;R4;F4;R5;F5;R6;F6;R7;F7;R8;F8;R9;F9;R10;F10;R11;F11;R12;F12;R13;F13;R14;F14;R15;F15;R16;F16;R17;F17;R18;F18;R19;F19;R20;F20;R1;R1;F1;C1;F1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('lastShown', '30');
        Observer.Expect('lastLog', '29:R20;R21;F21;R22;F22;R23;F23;R24;F24;R25;F25;R26;F26;R27;F27;R28;F28;R29;F29;R30;F30;F0;C0;F0;R30;R30;F30;C30;F30');
        Observer.Expect('lastValCalcCol', 'v30');
        Observer.Expect('lastValLogCalcCol', '0:');
        Observer.Expect('prev', 'Yes');
        Observer.Expect('prevShown', '29');
        Observer.Expect('prevLog', '5:R29;R29;F29;C29;F29');
        Observer.Expect('prevValCalcCol', 'v29');
        Observer.Expect('prevValLogCalcCol', '0:');
        Observer.Expect('next', 'Yes');
        Observer.Expect('nextShown', '30');
        Observer.Expect('nextLog', '5:R30;R30;F30;C30;F30');
        Observer.Expect('nextValCalcCol', 'v30');
        Observer.Expect('nextValLogCalcCol', '0:');
        Observer.Expect('first', 'Yes');
        Observer.Expect('firstShown', '1');
        Observer.Expect('firstLog', '5:R1;R1;F1;C1;F1');
        Observer.Expect('firstValCalcCol', 'v1');
        Observer.Expect('firstValLogCalcCol', '0:');
        Observer.Verify();
    end;



    [Test]
    procedure FnEdit_OpenEdit_39Rows()
    // CLAIM: 39 rows: OpenEdit() reads 45 entries; Last() Yes, row 39, 47 row trigger entries; Previous() Yes, row 38, 5 row trigger entries; Next() Yes, row 39, 5 row trigger entries; First() Yes, row 1, 5 row trigger entries
    var
        P: TestPage "LLR Fn Edit";
    begin
        Initialize(39);
        P.OpenEdit();
        Observer.Observe('open', Log.Take());
        Observer.Observe('last', Format(P.Last()));
        Observer.Observe('lastShown', P.Id.Value());
        Observer.Observe('lastLog', Log.Take());
        Observer.Observe('lastValCalcCol', P.CalcCol.Value());
        Observer.Observe('lastValLogCalcCol', Log.Take());
        Observer.Observe('prev', Format(P.Previous()));
        Observer.Observe('prevShown', P.Id.Value());
        Observer.Observe('prevLog', Log.Take());
        Observer.Observe('prevValCalcCol', P.CalcCol.Value());
        Observer.Observe('prevValLogCalcCol', Log.Take());
        Observer.Observe('next', Format(P.Next()));
        Observer.Observe('nextShown', P.Id.Value());
        Observer.Observe('nextLog', Log.Take());
        Observer.Observe('nextValCalcCol', P.CalcCol.Value());
        Observer.Observe('nextValLogCalcCol', Log.Take());
        Observer.Observe('first', Format(P.First()));
        Observer.Observe('firstShown', P.Id.Value());
        Observer.Observe('firstLog', Log.Take());
        Observer.Observe('firstValCalcCol', P.CalcCol.Value());
        Observer.Observe('firstValLogCalcCol', Log.Take());
        P.Close();
        Observer.Expect('open', '45:R1;F1;R2;F2;R3;F3;R4;F4;R5;F5;R6;F6;R7;F7;R8;F8;R9;F9;R10;F10;R11;F11;R12;F12;R13;F13;R14;F14;R15;F15;R16;F16;R17;F17;R18;F18;R19;F19;R20;F20;R1;R1;F1;C1;F1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('lastShown', '39');
        Observer.Expect('lastLog', '47:R20;R21;F21;R22;F22;R23;F23;R24;F24;R25;F25;R26;F26;R27;F27;R28;F28;R29;F29;R30;F30;R31;F31;R32;F32;R33;F33;R34;F34;R35;F35;R36;F36;R37;F37;R38;F38;R39;F39;F0;C0;F0;R39;R39;F39;C39;F39');
        Observer.Expect('lastValCalcCol', 'v39');
        Observer.Expect('lastValLogCalcCol', '0:');
        Observer.Expect('prev', 'Yes');
        Observer.Expect('prevShown', '38');
        Observer.Expect('prevLog', '5:R38;R38;F38;C38;F38');
        Observer.Expect('prevValCalcCol', 'v38');
        Observer.Expect('prevValLogCalcCol', '0:');
        Observer.Expect('next', 'Yes');
        Observer.Expect('nextShown', '39');
        Observer.Expect('nextLog', '5:R39;R39;F39;C39;F39');
        Observer.Expect('nextValCalcCol', 'v39');
        Observer.Expect('nextValLogCalcCol', '0:');
        Observer.Expect('first', 'Yes');
        Observer.Expect('firstShown', '1');
        Observer.Expect('firstLog', '5:R1;R1;F1;C1;F1');
        Observer.Expect('firstValCalcCol', 'v1');
        Observer.Expect('firstValLogCalcCol', '0:');
        Observer.Verify();
    end;



    [Test]
    procedure FnEdit_OpenEdit_40Rows()
    // CLAIM: 40 rows: OpenEdit() reads 45 entries; Last() Yes, row 40, 49 row trigger entries; Previous() Yes, row 39, 5 row trigger entries; Next() Yes, row 40, 5 row trigger entries; First() Yes, row 1, 5 row trigger entries
    var
        P: TestPage "LLR Fn Edit";
    begin
        Initialize(40);
        P.OpenEdit();
        Observer.Observe('open', Log.Take());
        Observer.Observe('last', Format(P.Last()));
        Observer.Observe('lastShown', P.Id.Value());
        Observer.Observe('lastLog', Log.Take());
        Observer.Observe('lastValCalcCol', P.CalcCol.Value());
        Observer.Observe('lastValLogCalcCol', Log.Take());
        Observer.Observe('prev', Format(P.Previous()));
        Observer.Observe('prevShown', P.Id.Value());
        Observer.Observe('prevLog', Log.Take());
        Observer.Observe('prevValCalcCol', P.CalcCol.Value());
        Observer.Observe('prevValLogCalcCol', Log.Take());
        Observer.Observe('next', Format(P.Next()));
        Observer.Observe('nextShown', P.Id.Value());
        Observer.Observe('nextLog', Log.Take());
        Observer.Observe('nextValCalcCol', P.CalcCol.Value());
        Observer.Observe('nextValLogCalcCol', Log.Take());
        Observer.Observe('first', Format(P.First()));
        Observer.Observe('firstShown', P.Id.Value());
        Observer.Observe('firstLog', Log.Take());
        Observer.Observe('firstValCalcCol', P.CalcCol.Value());
        Observer.Observe('firstValLogCalcCol', Log.Take());
        P.Close();
        Observer.Expect('open', '45:R1;F1;R2;F2;R3;F3;R4;F4;R5;F5;R6;F6;R7;F7;R8;F8;R9;F9;R10;F10;R11;F11;R12;F12;R13;F13;R14;F14;R15;F15;R16;F16;R17;F17;R18;F18;R19;F19;R20;F20;R1;R1;F1;C1;F1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('lastShown', '40');
        Observer.Expect('lastLog', '49:R20;R21;F21;R22;F22;R23;F23;R24;F24;R25;F25;R26;F26;R27;F27;R28;F28;R29;F29;R30;F30;R31;F31;R32;F32;R33;F33;R34;F34;R35;F35;R36;F36;R37;F37;R38;F38;R39;F39;R40;F40;F0;C0;F0;R40;R40;F40;C40;F40');
        Observer.Expect('lastValCalcCol', 'v40');
        Observer.Expect('lastValLogCalcCol', '0:');
        Observer.Expect('prev', 'Yes');
        Observer.Expect('prevShown', '39');
        Observer.Expect('prevLog', '5:R39;R39;F39;C39;F39');
        Observer.Expect('prevValCalcCol', 'v39');
        Observer.Expect('prevValLogCalcCol', '0:');
        Observer.Expect('next', 'Yes');
        Observer.Expect('nextShown', '40');
        Observer.Expect('nextLog', '5:R40;R40;F40;C40;F40');
        Observer.Expect('nextValCalcCol', 'v40');
        Observer.Expect('nextValLogCalcCol', '0:');
        Observer.Expect('first', 'Yes');
        Observer.Expect('firstShown', '1');
        Observer.Expect('firstLog', '5:R1;R1;F1;C1;F1');
        Observer.Expect('firstValCalcCol', 'v1');
        Observer.Expect('firstValLogCalcCol', '0:');
        Observer.Verify();
    end;



    [Test]
    procedure FnEdit_OpenEdit_41Rows()
    // CLAIM: 41 rows: OpenEdit() reads 45 entries; Last() Yes, row 41, 51 row trigger entries; Previous() Yes, row 40, 5 row trigger entries; Next() Yes, row 41, 5 row trigger entries; First() Yes, row 1, 5 row trigger entries
    var
        P: TestPage "LLR Fn Edit";
    begin
        Initialize(41);
        P.OpenEdit();
        Observer.Observe('open', Log.Take());
        Observer.Observe('last', Format(P.Last()));
        Observer.Observe('lastShown', P.Id.Value());
        Observer.Observe('lastLog', Log.Take());
        Observer.Observe('lastValCalcCol', P.CalcCol.Value());
        Observer.Observe('lastValLogCalcCol', Log.Take());
        Observer.Observe('prev', Format(P.Previous()));
        Observer.Observe('prevShown', P.Id.Value());
        Observer.Observe('prevLog', Log.Take());
        Observer.Observe('prevValCalcCol', P.CalcCol.Value());
        Observer.Observe('prevValLogCalcCol', Log.Take());
        Observer.Observe('next', Format(P.Next()));
        Observer.Observe('nextShown', P.Id.Value());
        Observer.Observe('nextLog', Log.Take());
        Observer.Observe('nextValCalcCol', P.CalcCol.Value());
        Observer.Observe('nextValLogCalcCol', Log.Take());
        Observer.Observe('first', Format(P.First()));
        Observer.Observe('firstShown', P.Id.Value());
        Observer.Observe('firstLog', Log.Take());
        Observer.Observe('firstValCalcCol', P.CalcCol.Value());
        Observer.Observe('firstValLogCalcCol', Log.Take());
        P.Close();
        Observer.Expect('open', '45:R1;F1;R2;F2;R3;F3;R4;F4;R5;F5;R6;F6;R7;F7;R8;F8;R9;F9;R10;F10;R11;F11;R12;F12;R13;F13;R14;F14;R15;F15;R16;F16;R17;F17;R18;F18;R19;F19;R20;F20;R1;R1;F1;C1;F1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('lastShown', '41');
        Observer.Expect('lastLog', '51:R20;R21;F21;R22;F22;R23;F23;R24;F24;R25;F25;R26;F26;R27;F27;R28;F28;R29;F29;R30;F30;R31;F31;R32;F32;R33;F33;R34;F34;R35;F35;R36;F36;R37;F37;R38;F38;R39;F39;R40;F40;R41;F41;F0;C0;F0;R41;R41;F41;C41;F41');
        Observer.Expect('lastValCalcCol', 'v41');
        Observer.Expect('lastValLogCalcCol', '0:');
        Observer.Expect('prev', 'Yes');
        Observer.Expect('prevShown', '40');
        Observer.Expect('prevLog', '5:R40;R40;F40;C40;F40');
        Observer.Expect('prevValCalcCol', 'v40');
        Observer.Expect('prevValLogCalcCol', '0:');
        Observer.Expect('next', 'Yes');
        Observer.Expect('nextShown', '41');
        Observer.Expect('nextLog', '5:R41;R41;F41;C41;F41');
        Observer.Expect('nextValCalcCol', 'v41');
        Observer.Expect('nextValLogCalcCol', '0:');
        Observer.Expect('first', 'Yes');
        Observer.Expect('firstShown', '1');
        Observer.Expect('firstLog', '5:R1;R1;F1;C1;F1');
        Observer.Expect('firstValCalcCol', 'v1');
        Observer.Expect('firstValLogCalcCol', '0:');
        Observer.Verify();
    end;



    [Test]
    procedure FnEdit_OpenEdit_60Rows()
    // CLAIM: 60 rows: OpenEdit() reads 45 entries; Last() Yes, row 60, 89 row trigger entries; Previous() Yes, row 59, 5 row trigger entries; Next() Yes, row 60, 5 row trigger entries; First() Yes, row 1, 5 row trigger entries
    var
        P: TestPage "LLR Fn Edit";
    begin
        Initialize(60);
        P.OpenEdit();
        Observer.Observe('open', Log.Take());
        Observer.Observe('last', Format(P.Last()));
        Observer.Observe('lastShown', P.Id.Value());
        Observer.Observe('lastLog', Log.Take());
        Observer.Observe('lastValCalcCol', P.CalcCol.Value());
        Observer.Observe('lastValLogCalcCol', Log.Take());
        Observer.Observe('prev', Format(P.Previous()));
        Observer.Observe('prevShown', P.Id.Value());
        Observer.Observe('prevLog', Log.Take());
        Observer.Observe('prevValCalcCol', P.CalcCol.Value());
        Observer.Observe('prevValLogCalcCol', Log.Take());
        Observer.Observe('next', Format(P.Next()));
        Observer.Observe('nextShown', P.Id.Value());
        Observer.Observe('nextLog', Log.Take());
        Observer.Observe('nextValCalcCol', P.CalcCol.Value());
        Observer.Observe('nextValLogCalcCol', Log.Take());
        Observer.Observe('first', Format(P.First()));
        Observer.Observe('firstShown', P.Id.Value());
        Observer.Observe('firstLog', Log.Take());
        Observer.Observe('firstValCalcCol', P.CalcCol.Value());
        Observer.Observe('firstValLogCalcCol', Log.Take());
        P.Close();
        Observer.Expect('open', '45:R1;F1;R2;F2;R3;F3;R4;F4;R5;F5;R6;F6;R7;F7;R8;F8;R9;F9;R10;F10;R11;F11;R12;F12;R13;F13;R14;F14;R15;F15;R16;F16;R17;F17;R18;F18;R19;F19;R20;F20;R1;R1;F1;C1;F1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('lastShown', '60');
        Observer.Expect('lastLog', '89:R20;R21;F21;R22;F22;R23;F23;R24;F24;R25;F25;R26;F26;R27;F27;R28;F28;R29;F29;R30;F30;R31;F31;R32;F32;R33;F33;R34;F34;R35;F35;R36;F36;R37;F37;R38;F38;R39;F39;R40;F40;R41;F41;R42;F42;R43;F43;R44;F44;R45;F45;R46;F46;R47;F47;R48;F48;R49;F49;R50;F50;R51;F51;R52;F52;R53;F53;R54;F54;R55;F55;R56;F56;R57;F57;R58;F58;R59;F59;R60;F60;F0;C0;F0;R60;R60;F60;C60;F60');
        Observer.Expect('lastValCalcCol', 'v60');
        Observer.Expect('lastValLogCalcCol', '0:');
        Observer.Expect('prev', 'Yes');
        Observer.Expect('prevShown', '59');
        Observer.Expect('prevLog', '5:R59;R59;F59;C59;F59');
        Observer.Expect('prevValCalcCol', 'v59');
        Observer.Expect('prevValLogCalcCol', '0:');
        Observer.Expect('next', 'Yes');
        Observer.Expect('nextShown', '60');
        Observer.Expect('nextLog', '5:R60;R60;F60;C60;F60');
        Observer.Expect('nextValCalcCol', 'v60');
        Observer.Expect('nextValLogCalcCol', '0:');
        Observer.Expect('first', 'Yes');
        Observer.Expect('firstShown', '1');
        Observer.Expect('firstLog', '5:R1;R1;F1;C1;F1');
        Observer.Expect('firstValCalcCol', 'v1');
        Observer.Expect('firstValLogCalcCol', '0:');
        Observer.Verify();
    end;



    [Test]
    procedure ExtEditBase_OpenEdit_20Rows()
    // CLAIM: 20 rows: OpenEdit() reads 45 entries; Last() Yes, row 20, 8 row trigger entries; Previous() Yes, row 19, 5 row trigger entries; Next() Yes, row 20, 5 row trigger entries; First() Yes, row 1, 5 row trigger entries
    var
        P: TestPage "LLR Ext Edit Base";
    begin
        Initialize(20);
        P.OpenEdit();
        Observer.Observe('open', Log.Take());
        Observer.Observe('last', Format(P.Last()));
        Observer.Observe('lastShown', P.Id.Value());
        Observer.Observe('lastLog', Log.Take());
        Observer.Observe('lastValExtCalc', P.ExtCalc.Value());
        Observer.Observe('lastValLogExtCalc', Log.Take());
        Observer.Observe('prev', Format(P.Previous()));
        Observer.Observe('prevShown', P.Id.Value());
        Observer.Observe('prevLog', Log.Take());
        Observer.Observe('prevValExtCalc', P.ExtCalc.Value());
        Observer.Observe('prevValLogExtCalc', Log.Take());
        Observer.Observe('next', Format(P.Next()));
        Observer.Observe('nextShown', P.Id.Value());
        Observer.Observe('nextLog', Log.Take());
        Observer.Observe('nextValExtCalc', P.ExtCalc.Value());
        Observer.Observe('nextValLogExtCalc', Log.Take());
        Observer.Observe('first', Format(P.First()));
        Observer.Observe('firstShown', P.Id.Value());
        Observer.Observe('firstLog', Log.Take());
        Observer.Observe('firstValExtCalc', P.ExtCalc.Value());
        Observer.Observe('firstValLogExtCalc', Log.Take());
        P.Close();
        Observer.Expect('open', '45:R1;X1;R2;X2;R3;X3;R4;X4;R5;X5;R6;X6;R7;X7;R8;X8;R9;X9;R10;X10;R11;X11;R12;X12;R13;X13;R14;X14;R15;X15;R16;X16;R17;X17;R18;X18;R19;X19;R20;X20;R1;R1;X1;C1;X1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('lastShown', '20');
        Observer.Expect('lastLog', '8:X0;C0;X0;R20;R20;X20;C20;X20');
        Observer.Expect('lastValExtCalc', 'x20');
        Observer.Expect('lastValLogExtCalc', '0:');
        Observer.Expect('prev', 'Yes');
        Observer.Expect('prevShown', '19');
        Observer.Expect('prevLog', '5:R19;R19;X19;C19;X19');
        Observer.Expect('prevValExtCalc', 'x19');
        Observer.Expect('prevValLogExtCalc', '0:');
        Observer.Expect('next', 'Yes');
        Observer.Expect('nextShown', '20');
        Observer.Expect('nextLog', '5:R20;R20;X20;C20;X20');
        Observer.Expect('nextValExtCalc', 'x20');
        Observer.Expect('nextValLogExtCalc', '0:');
        Observer.Expect('first', 'Yes');
        Observer.Expect('firstShown', '1');
        Observer.Expect('firstLog', '5:R1;R1;X1;C1;X1');
        Observer.Expect('firstValExtCalc', 'x1');
        Observer.Expect('firstValLogExtCalc', '0:');
        Observer.Verify();
    end;



    [Test]
    procedure ExtEditBase_OpenEdit_21Rows()
    // CLAIM: 21 rows: OpenEdit() reads 45 entries; Last() Yes, row 21, 11 row trigger entries; Previous() Yes, row 20, 5 row trigger entries; Next() Yes, row 21, 5 row trigger entries; First() Yes, row 1, 5 row trigger entries
    var
        P: TestPage "LLR Ext Edit Base";
    begin
        Initialize(21);
        P.OpenEdit();
        Observer.Observe('open', Log.Take());
        Observer.Observe('last', Format(P.Last()));
        Observer.Observe('lastShown', P.Id.Value());
        Observer.Observe('lastLog', Log.Take());
        Observer.Observe('lastValExtCalc', P.ExtCalc.Value());
        Observer.Observe('lastValLogExtCalc', Log.Take());
        Observer.Observe('prev', Format(P.Previous()));
        Observer.Observe('prevShown', P.Id.Value());
        Observer.Observe('prevLog', Log.Take());
        Observer.Observe('prevValExtCalc', P.ExtCalc.Value());
        Observer.Observe('prevValLogExtCalc', Log.Take());
        Observer.Observe('next', Format(P.Next()));
        Observer.Observe('nextShown', P.Id.Value());
        Observer.Observe('nextLog', Log.Take());
        Observer.Observe('nextValExtCalc', P.ExtCalc.Value());
        Observer.Observe('nextValLogExtCalc', Log.Take());
        Observer.Observe('first', Format(P.First()));
        Observer.Observe('firstShown', P.Id.Value());
        Observer.Observe('firstLog', Log.Take());
        Observer.Observe('firstValExtCalc', P.ExtCalc.Value());
        Observer.Observe('firstValLogExtCalc', Log.Take());
        P.Close();
        Observer.Expect('open', '45:R1;X1;R2;X2;R3;X3;R4;X4;R5;X5;R6;X6;R7;X7;R8;X8;R9;X9;R10;X10;R11;X11;R12;X12;R13;X13;R14;X14;R15;X15;R16;X16;R17;X17;R18;X18;R19;X19;R20;X20;R1;R1;X1;C1;X1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('lastShown', '21');
        Observer.Expect('lastLog', '11:R20;R21;X21;X0;C0;X0;R21;R21;X21;C21;X21');
        Observer.Expect('lastValExtCalc', 'x21');
        Observer.Expect('lastValLogExtCalc', '0:');
        Observer.Expect('prev', 'Yes');
        Observer.Expect('prevShown', '20');
        Observer.Expect('prevLog', '5:R20;R20;X20;C20;X20');
        Observer.Expect('prevValExtCalc', 'x20');
        Observer.Expect('prevValLogExtCalc', '0:');
        Observer.Expect('next', 'Yes');
        Observer.Expect('nextShown', '21');
        Observer.Expect('nextLog', '5:R21;R21;X21;C21;X21');
        Observer.Expect('nextValExtCalc', 'x21');
        Observer.Expect('nextValLogExtCalc', '0:');
        Observer.Expect('first', 'Yes');
        Observer.Expect('firstShown', '1');
        Observer.Expect('firstLog', '5:R1;R1;X1;C1;X1');
        Observer.Expect('firstValExtCalc', 'x1');
        Observer.Expect('firstValLogExtCalc', '0:');
        Observer.Verify();
    end;



    [Test]
    procedure ExtEditBase_OpenEdit_30Rows()
    // CLAIM: 30 rows: OpenEdit() reads 45 entries; Last() Yes, row 30, 29 row trigger entries; Previous() Yes, row 29, 5 row trigger entries; Next() Yes, row 30, 5 row trigger entries; First() Yes, row 1, 5 row trigger entries
    var
        P: TestPage "LLR Ext Edit Base";
    begin
        Initialize(30);
        P.OpenEdit();
        Observer.Observe('open', Log.Take());
        Observer.Observe('last', Format(P.Last()));
        Observer.Observe('lastShown', P.Id.Value());
        Observer.Observe('lastLog', Log.Take());
        Observer.Observe('lastValExtCalc', P.ExtCalc.Value());
        Observer.Observe('lastValLogExtCalc', Log.Take());
        Observer.Observe('prev', Format(P.Previous()));
        Observer.Observe('prevShown', P.Id.Value());
        Observer.Observe('prevLog', Log.Take());
        Observer.Observe('prevValExtCalc', P.ExtCalc.Value());
        Observer.Observe('prevValLogExtCalc', Log.Take());
        Observer.Observe('next', Format(P.Next()));
        Observer.Observe('nextShown', P.Id.Value());
        Observer.Observe('nextLog', Log.Take());
        Observer.Observe('nextValExtCalc', P.ExtCalc.Value());
        Observer.Observe('nextValLogExtCalc', Log.Take());
        Observer.Observe('first', Format(P.First()));
        Observer.Observe('firstShown', P.Id.Value());
        Observer.Observe('firstLog', Log.Take());
        Observer.Observe('firstValExtCalc', P.ExtCalc.Value());
        Observer.Observe('firstValLogExtCalc', Log.Take());
        P.Close();
        Observer.Expect('open', '45:R1;X1;R2;X2;R3;X3;R4;X4;R5;X5;R6;X6;R7;X7;R8;X8;R9;X9;R10;X10;R11;X11;R12;X12;R13;X13;R14;X14;R15;X15;R16;X16;R17;X17;R18;X18;R19;X19;R20;X20;R1;R1;X1;C1;X1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('lastShown', '30');
        Observer.Expect('lastLog', '29:R20;R21;X21;R22;X22;R23;X23;R24;X24;R25;X25;R26;X26;R27;X27;R28;X28;R29;X29;R30;X30;X0;C0;X0;R30;R30;X30;C30;X30');
        Observer.Expect('lastValExtCalc', 'x30');
        Observer.Expect('lastValLogExtCalc', '0:');
        Observer.Expect('prev', 'Yes');
        Observer.Expect('prevShown', '29');
        Observer.Expect('prevLog', '5:R29;R29;X29;C29;X29');
        Observer.Expect('prevValExtCalc', 'x29');
        Observer.Expect('prevValLogExtCalc', '0:');
        Observer.Expect('next', 'Yes');
        Observer.Expect('nextShown', '30');
        Observer.Expect('nextLog', '5:R30;R30;X30;C30;X30');
        Observer.Expect('nextValExtCalc', 'x30');
        Observer.Expect('nextValLogExtCalc', '0:');
        Observer.Expect('first', 'Yes');
        Observer.Expect('firstShown', '1');
        Observer.Expect('firstLog', '5:R1;R1;X1;C1;X1');
        Observer.Expect('firstValExtCalc', 'x1');
        Observer.Expect('firstValLogExtCalc', '0:');
        Observer.Verify();
    end;



    [Test]
    procedure ExtEditBase_OpenEdit_39Rows()
    // CLAIM: 39 rows: OpenEdit() reads 45 entries; Last() Yes, row 39, 47 row trigger entries; Previous() Yes, row 38, 5 row trigger entries; Next() Yes, row 39, 5 row trigger entries; First() Yes, row 1, 5 row trigger entries
    var
        P: TestPage "LLR Ext Edit Base";
    begin
        Initialize(39);
        P.OpenEdit();
        Observer.Observe('open', Log.Take());
        Observer.Observe('last', Format(P.Last()));
        Observer.Observe('lastShown', P.Id.Value());
        Observer.Observe('lastLog', Log.Take());
        Observer.Observe('lastValExtCalc', P.ExtCalc.Value());
        Observer.Observe('lastValLogExtCalc', Log.Take());
        Observer.Observe('prev', Format(P.Previous()));
        Observer.Observe('prevShown', P.Id.Value());
        Observer.Observe('prevLog', Log.Take());
        Observer.Observe('prevValExtCalc', P.ExtCalc.Value());
        Observer.Observe('prevValLogExtCalc', Log.Take());
        Observer.Observe('next', Format(P.Next()));
        Observer.Observe('nextShown', P.Id.Value());
        Observer.Observe('nextLog', Log.Take());
        Observer.Observe('nextValExtCalc', P.ExtCalc.Value());
        Observer.Observe('nextValLogExtCalc', Log.Take());
        Observer.Observe('first', Format(P.First()));
        Observer.Observe('firstShown', P.Id.Value());
        Observer.Observe('firstLog', Log.Take());
        Observer.Observe('firstValExtCalc', P.ExtCalc.Value());
        Observer.Observe('firstValLogExtCalc', Log.Take());
        P.Close();
        Observer.Expect('open', '45:R1;X1;R2;X2;R3;X3;R4;X4;R5;X5;R6;X6;R7;X7;R8;X8;R9;X9;R10;X10;R11;X11;R12;X12;R13;X13;R14;X14;R15;X15;R16;X16;R17;X17;R18;X18;R19;X19;R20;X20;R1;R1;X1;C1;X1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('lastShown', '39');
        Observer.Expect('lastLog', '47:R20;R21;X21;R22;X22;R23;X23;R24;X24;R25;X25;R26;X26;R27;X27;R28;X28;R29;X29;R30;X30;R31;X31;R32;X32;R33;X33;R34;X34;R35;X35;R36;X36;R37;X37;R38;X38;R39;X39;X0;C0;X0;R39;R39;X39;C39;X39');
        Observer.Expect('lastValExtCalc', 'x39');
        Observer.Expect('lastValLogExtCalc', '0:');
        Observer.Expect('prev', 'Yes');
        Observer.Expect('prevShown', '38');
        Observer.Expect('prevLog', '5:R38;R38;X38;C38;X38');
        Observer.Expect('prevValExtCalc', 'x38');
        Observer.Expect('prevValLogExtCalc', '0:');
        Observer.Expect('next', 'Yes');
        Observer.Expect('nextShown', '39');
        Observer.Expect('nextLog', '5:R39;R39;X39;C39;X39');
        Observer.Expect('nextValExtCalc', 'x39');
        Observer.Expect('nextValLogExtCalc', '0:');
        Observer.Expect('first', 'Yes');
        Observer.Expect('firstShown', '1');
        Observer.Expect('firstLog', '5:R1;R1;X1;C1;X1');
        Observer.Expect('firstValExtCalc', 'x1');
        Observer.Expect('firstValLogExtCalc', '0:');
        Observer.Verify();
    end;



    [Test]
    procedure ExtEditBase_OpenEdit_40Rows()
    // CLAIM: 40 rows: OpenEdit() reads 45 entries; Last() Yes, row 40, 49 row trigger entries; Previous() Yes, row 39, 5 row trigger entries; Next() Yes, row 40, 5 row trigger entries; First() Yes, row 1, 5 row trigger entries
    var
        P: TestPage "LLR Ext Edit Base";
    begin
        Initialize(40);
        P.OpenEdit();
        Observer.Observe('open', Log.Take());
        Observer.Observe('last', Format(P.Last()));
        Observer.Observe('lastShown', P.Id.Value());
        Observer.Observe('lastLog', Log.Take());
        Observer.Observe('lastValExtCalc', P.ExtCalc.Value());
        Observer.Observe('lastValLogExtCalc', Log.Take());
        Observer.Observe('prev', Format(P.Previous()));
        Observer.Observe('prevShown', P.Id.Value());
        Observer.Observe('prevLog', Log.Take());
        Observer.Observe('prevValExtCalc', P.ExtCalc.Value());
        Observer.Observe('prevValLogExtCalc', Log.Take());
        Observer.Observe('next', Format(P.Next()));
        Observer.Observe('nextShown', P.Id.Value());
        Observer.Observe('nextLog', Log.Take());
        Observer.Observe('nextValExtCalc', P.ExtCalc.Value());
        Observer.Observe('nextValLogExtCalc', Log.Take());
        Observer.Observe('first', Format(P.First()));
        Observer.Observe('firstShown', P.Id.Value());
        Observer.Observe('firstLog', Log.Take());
        Observer.Observe('firstValExtCalc', P.ExtCalc.Value());
        Observer.Observe('firstValLogExtCalc', Log.Take());
        P.Close();
        Observer.Expect('open', '45:R1;X1;R2;X2;R3;X3;R4;X4;R5;X5;R6;X6;R7;X7;R8;X8;R9;X9;R10;X10;R11;X11;R12;X12;R13;X13;R14;X14;R15;X15;R16;X16;R17;X17;R18;X18;R19;X19;R20;X20;R1;R1;X1;C1;X1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('lastShown', '40');
        Observer.Expect('lastLog', '49:R20;R21;X21;R22;X22;R23;X23;R24;X24;R25;X25;R26;X26;R27;X27;R28;X28;R29;X29;R30;X30;R31;X31;R32;X32;R33;X33;R34;X34;R35;X35;R36;X36;R37;X37;R38;X38;R39;X39;R40;X40;X0;C0;X0;R40;R40;X40;C40;X40');
        Observer.Expect('lastValExtCalc', 'x40');
        Observer.Expect('lastValLogExtCalc', '0:');
        Observer.Expect('prev', 'Yes');
        Observer.Expect('prevShown', '39');
        Observer.Expect('prevLog', '5:R39;R39;X39;C39;X39');
        Observer.Expect('prevValExtCalc', 'x39');
        Observer.Expect('prevValLogExtCalc', '0:');
        Observer.Expect('next', 'Yes');
        Observer.Expect('nextShown', '40');
        Observer.Expect('nextLog', '5:R40;R40;X40;C40;X40');
        Observer.Expect('nextValExtCalc', 'x40');
        Observer.Expect('nextValLogExtCalc', '0:');
        Observer.Expect('first', 'Yes');
        Observer.Expect('firstShown', '1');
        Observer.Expect('firstLog', '5:R1;R1;X1;C1;X1');
        Observer.Expect('firstValExtCalc', 'x1');
        Observer.Expect('firstValLogExtCalc', '0:');
        Observer.Verify();
    end;



    [Test]
    procedure ExtEditBase_OpenEdit_41Rows()
    // CLAIM: 41 rows: OpenEdit() reads 45 entries; Last() Yes, row 41, 51 row trigger entries; Previous() Yes, row 40, 5 row trigger entries; Next() Yes, row 41, 5 row trigger entries; First() Yes, row 1, 5 row trigger entries
    var
        P: TestPage "LLR Ext Edit Base";
    begin
        Initialize(41);
        P.OpenEdit();
        Observer.Observe('open', Log.Take());
        Observer.Observe('last', Format(P.Last()));
        Observer.Observe('lastShown', P.Id.Value());
        Observer.Observe('lastLog', Log.Take());
        Observer.Observe('lastValExtCalc', P.ExtCalc.Value());
        Observer.Observe('lastValLogExtCalc', Log.Take());
        Observer.Observe('prev', Format(P.Previous()));
        Observer.Observe('prevShown', P.Id.Value());
        Observer.Observe('prevLog', Log.Take());
        Observer.Observe('prevValExtCalc', P.ExtCalc.Value());
        Observer.Observe('prevValLogExtCalc', Log.Take());
        Observer.Observe('next', Format(P.Next()));
        Observer.Observe('nextShown', P.Id.Value());
        Observer.Observe('nextLog', Log.Take());
        Observer.Observe('nextValExtCalc', P.ExtCalc.Value());
        Observer.Observe('nextValLogExtCalc', Log.Take());
        Observer.Observe('first', Format(P.First()));
        Observer.Observe('firstShown', P.Id.Value());
        Observer.Observe('firstLog', Log.Take());
        Observer.Observe('firstValExtCalc', P.ExtCalc.Value());
        Observer.Observe('firstValLogExtCalc', Log.Take());
        P.Close();
        Observer.Expect('open', '45:R1;X1;R2;X2;R3;X3;R4;X4;R5;X5;R6;X6;R7;X7;R8;X8;R9;X9;R10;X10;R11;X11;R12;X12;R13;X13;R14;X14;R15;X15;R16;X16;R17;X17;R18;X18;R19;X19;R20;X20;R1;R1;X1;C1;X1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('lastShown', '41');
        Observer.Expect('lastLog', '51:R20;R21;X21;R22;X22;R23;X23;R24;X24;R25;X25;R26;X26;R27;X27;R28;X28;R29;X29;R30;X30;R31;X31;R32;X32;R33;X33;R34;X34;R35;X35;R36;X36;R37;X37;R38;X38;R39;X39;R40;X40;R41;X41;X0;C0;X0;R41;R41;X41;C41;X41');
        Observer.Expect('lastValExtCalc', 'x41');
        Observer.Expect('lastValLogExtCalc', '0:');
        Observer.Expect('prev', 'Yes');
        Observer.Expect('prevShown', '40');
        Observer.Expect('prevLog', '5:R40;R40;X40;C40;X40');
        Observer.Expect('prevValExtCalc', 'x40');
        Observer.Expect('prevValLogExtCalc', '0:');
        Observer.Expect('next', 'Yes');
        Observer.Expect('nextShown', '41');
        Observer.Expect('nextLog', '5:R41;R41;X41;C41;X41');
        Observer.Expect('nextValExtCalc', 'x41');
        Observer.Expect('nextValLogExtCalc', '0:');
        Observer.Expect('first', 'Yes');
        Observer.Expect('firstShown', '1');
        Observer.Expect('firstLog', '5:R1;R1;X1;C1;X1');
        Observer.Expect('firstValExtCalc', 'x1');
        Observer.Expect('firstValLogExtCalc', '0:');
        Observer.Verify();
    end;



    [Test]
    procedure FnEditNoC_OpenEdit_21Rows()
    // CLAIM: 21 rows: OpenEdit() reads 41 entries; Last() Yes, row 21, 4 row trigger entries; Previous() Yes, row 20, 0 row trigger entries; Next() Yes, row 21, 0 row trigger entries; First() Yes, row 1, 0 row trigger entries
    var
        P: TestPage "LLR Fn Edit NoC";
    begin
        Initialize(21);
        P.OpenEdit();
        Observer.Observe('open', Log.Take());
        Observer.Observe('last', Format(P.Last()));
        Observer.Observe('lastShown', P.Id.Value());
        Observer.Observe('lastLog', Log.Take());
        Observer.Observe('lastValCalcCol', P.CalcCol.Value());
        Observer.Observe('lastValLogCalcCol', Log.Take());
        Observer.Observe('prev', Format(P.Previous()));
        Observer.Observe('prevShown', P.Id.Value());
        Observer.Observe('prevLog', Log.Take());
        Observer.Observe('prevValCalcCol', P.CalcCol.Value());
        Observer.Observe('prevValLogCalcCol', Log.Take());
        Observer.Observe('next', Format(P.Next()));
        Observer.Observe('nextShown', P.Id.Value());
        Observer.Observe('nextLog', Log.Take());
        Observer.Observe('nextValCalcCol', P.CalcCol.Value());
        Observer.Observe('nextValLogCalcCol', Log.Take());
        Observer.Observe('first', Format(P.First()));
        Observer.Observe('firstShown', P.Id.Value());
        Observer.Observe('firstLog', Log.Take());
        Observer.Observe('firstValCalcCol', P.CalcCol.Value());
        Observer.Observe('firstValLogCalcCol', Log.Take());
        P.Close();
        Observer.Expect('open', '41:R1;F1;R2;F2;R3;F3;R4;F4;R5;F5;R6;F6;R7;F7;R8;F8;R9;F9;R10;F10;R11;F11;R12;F12;R13;F13;R14;F14;R15;F15;R16;F16;R17;F17;R18;F18;R19;F19;R20;F20;R1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('lastShown', '21');
        Observer.Expect('lastLog', '4:R20;R21;F21;F0');
        Observer.Expect('lastValCalcCol', 'v21');
        Observer.Expect('lastValLogCalcCol', '0:');
        Observer.Expect('prev', 'Yes');
        Observer.Expect('prevShown', '20');
        Observer.Expect('prevLog', '0:');
        Observer.Expect('prevValCalcCol', 'v20');
        Observer.Expect('prevValLogCalcCol', '0:');
        Observer.Expect('next', 'Yes');
        Observer.Expect('nextShown', '21');
        Observer.Expect('nextLog', '0:');
        Observer.Expect('nextValCalcCol', 'v21');
        Observer.Expect('nextValLogCalcCol', '0:');
        Observer.Expect('first', 'Yes');
        Observer.Expect('firstShown', '1');
        Observer.Expect('firstLog', '0:');
        Observer.Expect('firstValCalcCol', 'v1');
        Observer.Expect('firstValLogCalcCol', '0:');
        Observer.Verify();
    end;



    [Test]
    procedure FnEditNoC_OpenEdit_30Rows()
    // CLAIM: 30 rows: OpenEdit() reads 41 entries; Last() Yes, row 30, 22 row trigger entries; Previous() Yes, row 29, 0 row trigger entries; Next() Yes, row 30, 0 row trigger entries; First() Yes, row 1, 0 row trigger entries
    var
        P: TestPage "LLR Fn Edit NoC";
    begin
        Initialize(30);
        P.OpenEdit();
        Observer.Observe('open', Log.Take());
        Observer.Observe('last', Format(P.Last()));
        Observer.Observe('lastShown', P.Id.Value());
        Observer.Observe('lastLog', Log.Take());
        Observer.Observe('lastValCalcCol', P.CalcCol.Value());
        Observer.Observe('lastValLogCalcCol', Log.Take());
        Observer.Observe('prev', Format(P.Previous()));
        Observer.Observe('prevShown', P.Id.Value());
        Observer.Observe('prevLog', Log.Take());
        Observer.Observe('prevValCalcCol', P.CalcCol.Value());
        Observer.Observe('prevValLogCalcCol', Log.Take());
        Observer.Observe('next', Format(P.Next()));
        Observer.Observe('nextShown', P.Id.Value());
        Observer.Observe('nextLog', Log.Take());
        Observer.Observe('nextValCalcCol', P.CalcCol.Value());
        Observer.Observe('nextValLogCalcCol', Log.Take());
        Observer.Observe('first', Format(P.First()));
        Observer.Observe('firstShown', P.Id.Value());
        Observer.Observe('firstLog', Log.Take());
        Observer.Observe('firstValCalcCol', P.CalcCol.Value());
        Observer.Observe('firstValLogCalcCol', Log.Take());
        P.Close();
        Observer.Expect('open', '41:R1;F1;R2;F2;R3;F3;R4;F4;R5;F5;R6;F6;R7;F7;R8;F8;R9;F9;R10;F10;R11;F11;R12;F12;R13;F13;R14;F14;R15;F15;R16;F16;R17;F17;R18;F18;R19;F19;R20;F20;R1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('lastShown', '30');
        Observer.Expect('lastLog', '22:R20;R21;F21;R22;F22;R23;F23;R24;F24;R25;F25;R26;F26;R27;F27;R28;F28;R29;F29;R30;F30;F0');
        Observer.Expect('lastValCalcCol', 'v30');
        Observer.Expect('lastValLogCalcCol', '0:');
        Observer.Expect('prev', 'Yes');
        Observer.Expect('prevShown', '29');
        Observer.Expect('prevLog', '0:');
        Observer.Expect('prevValCalcCol', 'v29');
        Observer.Expect('prevValLogCalcCol', '0:');
        Observer.Expect('next', 'Yes');
        Observer.Expect('nextShown', '30');
        Observer.Expect('nextLog', '0:');
        Observer.Expect('nextValCalcCol', 'v30');
        Observer.Expect('nextValLogCalcCol', '0:');
        Observer.Expect('first', 'Yes');
        Observer.Expect('firstShown', '1');
        Observer.Expect('firstLog', '0:');
        Observer.Expect('firstValCalcCol', 'v1');
        Observer.Expect('firstValLogCalcCol', '0:');
        Observer.Verify();
    end;



    [Test]
    procedure FnEditNoC_OpenEdit_41Rows()
    // CLAIM: 41 rows: OpenEdit() reads 41 entries; Last() Yes, row 41, 44 row trigger entries; Previous() Yes, row 40, 0 row trigger entries; Next() Yes, row 41, 0 row trigger entries; First() Yes, row 1, 0 row trigger entries
    var
        P: TestPage "LLR Fn Edit NoC";
    begin
        Initialize(41);
        P.OpenEdit();
        Observer.Observe('open', Log.Take());
        Observer.Observe('last', Format(P.Last()));
        Observer.Observe('lastShown', P.Id.Value());
        Observer.Observe('lastLog', Log.Take());
        Observer.Observe('lastValCalcCol', P.CalcCol.Value());
        Observer.Observe('lastValLogCalcCol', Log.Take());
        Observer.Observe('prev', Format(P.Previous()));
        Observer.Observe('prevShown', P.Id.Value());
        Observer.Observe('prevLog', Log.Take());
        Observer.Observe('prevValCalcCol', P.CalcCol.Value());
        Observer.Observe('prevValLogCalcCol', Log.Take());
        Observer.Observe('next', Format(P.Next()));
        Observer.Observe('nextShown', P.Id.Value());
        Observer.Observe('nextLog', Log.Take());
        Observer.Observe('nextValCalcCol', P.CalcCol.Value());
        Observer.Observe('nextValLogCalcCol', Log.Take());
        Observer.Observe('first', Format(P.First()));
        Observer.Observe('firstShown', P.Id.Value());
        Observer.Observe('firstLog', Log.Take());
        Observer.Observe('firstValCalcCol', P.CalcCol.Value());
        Observer.Observe('firstValLogCalcCol', Log.Take());
        P.Close();
        Observer.Expect('open', '41:R1;F1;R2;F2;R3;F3;R4;F4;R5;F5;R6;F6;R7;F7;R8;F8;R9;F9;R10;F10;R11;F11;R12;F12;R13;F13;R14;F14;R15;F15;R16;F16;R17;F17;R18;F18;R19;F19;R20;F20;R1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('lastShown', '41');
        Observer.Expect('lastLog', '44:R20;R21;F21;R22;F22;R23;F23;R24;F24;R25;F25;R26;F26;R27;F27;R28;F28;R29;F29;R30;F30;R31;F31;R32;F32;R33;F33;R34;F34;R35;F35;R36;F36;R37;F37;R38;F38;R39;F39;R40;F40;R41;F41;F0');
        Observer.Expect('lastValCalcCol', 'v41');
        Observer.Expect('lastValLogCalcCol', '0:');
        Observer.Expect('prev', 'Yes');
        Observer.Expect('prevShown', '40');
        Observer.Expect('prevLog', '0:');
        Observer.Expect('prevValCalcCol', 'v40');
        Observer.Expect('prevValLogCalcCol', '0:');
        Observer.Expect('next', 'Yes');
        Observer.Expect('nextShown', '41');
        Observer.Expect('nextLog', '0:');
        Observer.Expect('nextValCalcCol', 'v41');
        Observer.Expect('nextValLogCalcCol', '0:');
        Observer.Expect('first', 'Yes');
        Observer.Expect('firstShown', '1');
        Observer.Expect('firstLog', '0:');
        Observer.Expect('firstValCalcCol', 'v1');
        Observer.Expect('firstValLogCalcCol', '0:');
        Observer.Verify();
    end;



    [Test]
    [HandlerFunctions('HandleFn')]
    procedure Fn_LookupVar_41Rows()
    var
        Pg: Page "LLR Fn";
        Row: Record "LLR Row";
    begin
        Initialize(41);
        Pg.LookupMode(true);
        Observer.Observe('runModal', Format(Pg.RunModal()));
        Observer.Observe('logAfter', Log.Take());
        Observer.Expect('open', '45:R1;F1;R2;F2;R3;F3;R4;F4;R5;F5;R6;F6;R7;F7;R8;F8;R9;F9;R10;F10;R11;F11;R12;F12;R13;F13;R14;F14;R15;F15;R16;F16;R17;F17;R18;F18;R19;F19;R20;F20;R1;R1;F1;C1;F1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('lastShown', '41');
        Observer.Expect('lastLog', '47:R20;R21;F21;R22;F22;R23;F23;R24;F24;R25;F25;R26;F26;R27;F27;R28;F28;R29;F29;R30;F30;R31;F31;R32;F32;R33;F33;R34;F34;R35;F35;R36;F36;R37;F37;R38;F38;R39;F39;R40;F40;R41;F41;R41;F41;C41;F41');
        Observer.Expect('lastValCalcCol', 'v41');
        Observer.Expect('lastValLogCalcCol', '0:');
        Observer.Expect('prev', 'Yes');
        Observer.Expect('prevShown', '40');
        Observer.Expect('prevLog', '5:R40;R40;F40;C40;F40');
        Observer.Expect('prevValCalcCol', 'v40');
        Observer.Expect('prevValLogCalcCol', '0:');
        Observer.Expect('next', 'Yes');
        Observer.Expect('nextShown', '41');
        Observer.Expect('nextLog', '5:R41;R41;F41;C41;F41');
        Observer.Expect('nextValCalcCol', 'v41');
        Observer.Expect('nextValLogCalcCol', '0:');
        Observer.Expect('runModal', 'LookupOK');
        Observer.Expect('logAfter', '0:');
        Observer.Verify();
    end;



    [ModalPageHandler]
    procedure HandleFn(var P: TestPage "LLR Fn")
    begin
        Observer.Observe('open', Log.Take());
        Observer.Observe('last', Format(P.Last()));
        Observer.Observe('lastShown', P.Id.Value());
        Observer.Observe('lastLog', Log.Take());
        Observer.Observe('lastValCalcCol', P.CalcCol.Value());
        Observer.Observe('lastValLogCalcCol', Log.Take());
        Observer.Observe('prev', Format(P.Previous()));
        Observer.Observe('prevShown', P.Id.Value());
        Observer.Observe('prevLog', Log.Take());
        Observer.Observe('prevValCalcCol', P.CalcCol.Value());
        Observer.Observe('prevValLogCalcCol', Log.Take());
        Observer.Observe('next', Format(P.Next()));
        Observer.Observe('nextShown', P.Id.Value());
        Observer.Observe('nextLog', Log.Take());
        Observer.Observe('nextValCalcCol', P.CalcCol.Value());
        Observer.Observe('nextValLogCalcCol', Log.Take());
        P.OK().Invoke();
    end;

    [Test]
    [HandlerFunctions('HandleExtBase')]
    procedure ExtBase_LookupVar_41Rows()
    var
        Pg: Page "LLR Ext Base";
        Row: Record "LLR Row";
    begin
        Initialize(41);
        Pg.LookupMode(true);
        Observer.Observe('runModal', Format(Pg.RunModal()));
        Observer.Observe('logAfter', Log.Take());
        Observer.Expect('open', '45:R1;X1;R2;X2;R3;X3;R4;X4;R5;X5;R6;X6;R7;X7;R8;X8;R9;X9;R10;X10;R11;X11;R12;X12;R13;X13;R14;X14;R15;X15;R16;X16;R17;X17;R18;X18;R19;X19;R20;X20;R1;R1;X1;C1;X1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('lastShown', '41');
        Observer.Expect('lastLog', '47:R20;R21;X21;R22;X22;R23;X23;R24;X24;R25;X25;R26;X26;R27;X27;R28;X28;R29;X29;R30;X30;R31;X31;R32;X32;R33;X33;R34;X34;R35;X35;R36;X36;R37;X37;R38;X38;R39;X39;R40;X40;R41;X41;R41;X41;C41;X41');
        Observer.Expect('lastValExtCalc', 'x41');
        Observer.Expect('lastValLogExtCalc', '0:');
        Observer.Expect('prev', 'Yes');
        Observer.Expect('prevShown', '40');
        Observer.Expect('prevLog', '5:R40;R40;X40;C40;X40');
        Observer.Expect('prevValExtCalc', 'x40');
        Observer.Expect('prevValLogExtCalc', '0:');
        Observer.Expect('next', 'Yes');
        Observer.Expect('nextShown', '41');
        Observer.Expect('nextLog', '5:R41;R41;X41;C41;X41');
        Observer.Expect('nextValExtCalc', 'x41');
        Observer.Expect('nextValLogExtCalc', '0:');
        Observer.Expect('runModal', 'LookupOK');
        Observer.Expect('logAfter', '0:');
        Observer.Verify();
    end;



    [ModalPageHandler]
    procedure HandleExtBase(var P: TestPage "LLR Ext Base")
    begin
        Observer.Observe('open', Log.Take());
        Observer.Observe('last', Format(P.Last()));
        Observer.Observe('lastShown', P.Id.Value());
        Observer.Observe('lastLog', Log.Take());
        Observer.Observe('lastValExtCalc', P.ExtCalc.Value());
        Observer.Observe('lastValLogExtCalc', Log.Take());
        Observer.Observe('prev', Format(P.Previous()));
        Observer.Observe('prevShown', P.Id.Value());
        Observer.Observe('prevLog', Log.Take());
        Observer.Observe('prevValExtCalc', P.ExtCalc.Value());
        Observer.Observe('prevValLogExtCalc', Log.Take());
        Observer.Observe('next', Format(P.Next()));
        Observer.Observe('nextShown', P.Id.Value());
        Observer.Observe('nextLog', Log.Take());
        Observer.Observe('nextValExtCalc', P.ExtCalc.Value());
        Observer.Observe('nextValLogExtCalc', Log.Take());
        P.OK().Invoke();
    end;

    [Test]
    [HandlerFunctions('HandleFnEdit')]
    procedure FnEdit_LookupVar_41Rows()
    var
        Pg: Page "LLR Fn Edit";
        Row: Record "LLR Row";
    begin
        Initialize(41);
        Pg.LookupMode(true);
        Observer.Observe('runModal', Format(Pg.RunModal()));
        Observer.Observe('logAfter', Log.Take());
        Observer.Expect('open', '45:R1;F1;R2;F2;R3;F3;R4;F4;R5;F5;R6;F6;R7;F7;R8;F8;R9;F9;R10;F10;R11;F11;R12;F12;R13;F13;R14;F14;R15;F15;R16;F16;R17;F17;R18;F18;R19;F19;R20;F20;R1;R1;F1;C1;F1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('lastShown', '41');
        Observer.Expect('lastLog', '47:R20;R21;F21;R22;F22;R23;F23;R24;F24;R25;F25;R26;F26;R27;F27;R28;F28;R29;F29;R30;F30;R31;F31;R32;F32;R33;F33;R34;F34;R35;F35;R36;F36;R37;F37;R38;F38;R39;F39;R40;F40;R41;F41;R41;F41;C41;F41');
        Observer.Expect('lastValCalcCol', 'v41');
        Observer.Expect('lastValLogCalcCol', '0:');
        Observer.Expect('prev', 'Yes');
        Observer.Expect('prevShown', '40');
        Observer.Expect('prevLog', '5:R40;R40;F40;C40;F40');
        Observer.Expect('prevValCalcCol', 'v40');
        Observer.Expect('prevValLogCalcCol', '0:');
        Observer.Expect('next', 'Yes');
        Observer.Expect('nextShown', '41');
        Observer.Expect('nextLog', '5:R41;R41;F41;C41;F41');
        Observer.Expect('nextValCalcCol', 'v41');
        Observer.Expect('nextValLogCalcCol', '0:');
        Observer.Expect('runModal', 'LookupOK');
        Observer.Expect('logAfter', '0:');
        Observer.Verify();
    end;



    [ModalPageHandler]
    procedure HandleFnEdit(var P: TestPage "LLR Fn Edit")
    begin
        Observer.Observe('open', Log.Take());
        Observer.Observe('last', Format(P.Last()));
        Observer.Observe('lastShown', P.Id.Value());
        Observer.Observe('lastLog', Log.Take());
        Observer.Observe('lastValCalcCol', P.CalcCol.Value());
        Observer.Observe('lastValLogCalcCol', Log.Take());
        Observer.Observe('prev', Format(P.Previous()));
        Observer.Observe('prevShown', P.Id.Value());
        Observer.Observe('prevLog', Log.Take());
        Observer.Observe('prevValCalcCol', P.CalcCol.Value());
        Observer.Observe('prevValLogCalcCol', Log.Take());
        Observer.Observe('next', Format(P.Next()));
        Observer.Observe('nextShown', P.Id.Value());
        Observer.Observe('nextLog', Log.Take());
        Observer.Observe('nextValCalcCol', P.CalcCol.Value());
        Observer.Observe('nextValLogCalcCol', Log.Take());
        P.OK().Invoke();
    end;

    [Test]
    [HandlerFunctions('HandleExtEditBase')]
    procedure ExtEditBase_LookupVar_41Rows()
    var
        Pg: Page "LLR Ext Edit Base";
        Row: Record "LLR Row";
    begin
        Initialize(41);
        Pg.LookupMode(true);
        Observer.Observe('runModal', Format(Pg.RunModal()));
        Observer.Observe('logAfter', Log.Take());
        Observer.Expect('open', '45:R1;X1;R2;X2;R3;X3;R4;X4;R5;X5;R6;X6;R7;X7;R8;X8;R9;X9;R10;X10;R11;X11;R12;X12;R13;X13;R14;X14;R15;X15;R16;X16;R17;X17;R18;X18;R19;X19;R20;X20;R1;R1;X1;C1;X1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('lastShown', '41');
        Observer.Expect('lastLog', '47:R20;R21;X21;R22;X22;R23;X23;R24;X24;R25;X25;R26;X26;R27;X27;R28;X28;R29;X29;R30;X30;R31;X31;R32;X32;R33;X33;R34;X34;R35;X35;R36;X36;R37;X37;R38;X38;R39;X39;R40;X40;R41;X41;R41;X41;C41;X41');
        Observer.Expect('lastValExtCalc', 'x41');
        Observer.Expect('lastValLogExtCalc', '0:');
        Observer.Expect('prev', 'Yes');
        Observer.Expect('prevShown', '40');
        Observer.Expect('prevLog', '5:R40;R40;X40;C40;X40');
        Observer.Expect('prevValExtCalc', 'x40');
        Observer.Expect('prevValLogExtCalc', '0:');
        Observer.Expect('next', 'Yes');
        Observer.Expect('nextShown', '41');
        Observer.Expect('nextLog', '5:R41;R41;X41;C41;X41');
        Observer.Expect('nextValExtCalc', 'x41');
        Observer.Expect('nextValLogExtCalc', '0:');
        Observer.Expect('runModal', 'LookupOK');
        Observer.Expect('logAfter', '0:');
        Observer.Verify();
    end;



    [ModalPageHandler]
    procedure HandleExtEditBase(var P: TestPage "LLR Ext Edit Base")
    begin
        Observer.Observe('open', Log.Take());
        Observer.Observe('last', Format(P.Last()));
        Observer.Observe('lastShown', P.Id.Value());
        Observer.Observe('lastLog', Log.Take());
        Observer.Observe('lastValExtCalc', P.ExtCalc.Value());
        Observer.Observe('lastValLogExtCalc', Log.Take());
        Observer.Observe('prev', Format(P.Previous()));
        Observer.Observe('prevShown', P.Id.Value());
        Observer.Observe('prevLog', Log.Take());
        Observer.Observe('prevValExtCalc', P.ExtCalc.Value());
        Observer.Observe('prevValLogExtCalc', Log.Take());
        Observer.Observe('next', Format(P.Next()));
        Observer.Observe('nextShown', P.Id.Value());
        Observer.Observe('nextLog', Log.Take());
        Observer.Observe('nextValExtCalc', P.ExtCalc.Value());
        Observer.Observe('nextValLogExtCalc', Log.Take());
        P.OK().Invoke();
    end;

}
