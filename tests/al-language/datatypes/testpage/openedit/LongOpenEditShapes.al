// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testpage/testpage-last-method
// Scope: in-scope (Cloud). TestPage.
// local object: OpenEdit with InsertAllowed false, OpenEdit with Editable false, lookup variable with Editable(false), function column (ids 85566-85570)
// Fixtures used: Probe Observer (codeunit 69160); own objects as listed
// Probe (al-runtime-rs issue 6924 / PR 10984 review round 1): Last() after OpenView / OpenEdit / lookup variable. Log: R OnAfterGetRecord, C OnAfterGetCurrRecord, F/X function column, E extension row trigger, F(..)/N(..) find triggers.
// Result (27.5, 28.5 and 29.0, identical): all three give the same walk as the Expect lines show, with no C0 (blank line): at 20 rows R20;R20;F20;C20;F20, at 21 rows R20;R21;F21;R21;F21;C21;F21, at 41 rows R<n>;F<n> for each row 21 to 41, then the last row again.
// CLAIM: OpenEdit with InsertAllowed false, OpenEdit with Editable false and a lookup variable with Editable(false) give after Last() the walk written in the Result line (R20;R20;F20;C20;F20 at 20 rows, R20;R21;F21;R21;F21;C21;F21 at 21 rows, one R/F pair per row from 21 to 41 at 41 rows) with no C0 (blank line).
// BC versions: 27, 28, 29

codeunit 85566 "LOF Edit Log"
{
    SingleInstance = true;
    var
        Text: Text;
        Entries: Integer;
        Cfg: Integer;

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

    procedure SetCfg(Value: Integer)
    begin
        Cfg := Value;
    end;

    procedure GetCfg(): Integer
    begin
        exit(Cfg);
    end;
}

page 85567 "LOF Edit Fn"
{
    PageType = List;
    SourceTable = "LOF Row";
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

    var
        Log: Codeunit "LOF Edit Log";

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
}

page 85568 "LOF Edit NoIns"
{
    PageType = List;
    SourceTable = "LOF Row";
    ApplicationArea = All;
    UsageCategory = None;
    InsertAllowed = false;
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

    var
        Log: Codeunit "LOF Edit Log";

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
}

page 85569 "LOF Edit NotEd"
{
    PageType = List;
    SourceTable = "LOF Row";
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

    var
        Log: Codeunit "LOF Edit Log";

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
}

codeunit 85570 "LOF Edit Tests"
{
    Subtype = Test;
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LOF Edit Log";

    local procedure Initialize(Count: Integer)
    var
        Row: Record "LOF Row";
        i: Integer;
    begin
        Observer.Discard();
        Row.DeleteAll();
        Log.Take();
        Log.SetCfg(0);
        for i := 1 to Count do begin
            Row.Init();
            Row.Id := i;
            Row.Name := 'N' + Format(i);
            Row.Insert();
        end;
    end;


    [Test]
    procedure NoInsert_OpenEdit_20Rows_Last()
    var
        P: TestPage "LOF Edit NoIns";
    begin
        Initialize(20);
        P.OpenEdit();
        Observer.Observe('open', Log.Take());
        Observer.Observe('last', Format(P.Last()));
        Observer.Observe('lastShown', P.Id.Value());
        Observer.Observe('lastLog', Log.Take());
        Observer.Observe('colCalcCol', P.CalcCol.Value());
        Observer.Observe('prev', Format(P.Previous()));
        Observer.Observe('prevShown', P.Id.Value());
        Observer.Observe('prevLog', Log.Take());
        P.Close();
        Observer.Expect('open', '45:R1;F1;R2;F2;R3;F3;R4;F4;R5;F5;R6;F6;R7;F7;R8;F8;R9;F9;R10;F10;R11;F11;R12;F12;R13;F13;R14;F14;R15;F15;R16;F16;R17;F17;R18;F18;R19;F19;R20;F20;R1;R1;F1;C1;F1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('lastShown', '20');
        Observer.Expect('lastLog', '5:R20;R20;F20;C20;F20');
        Observer.Expect('colCalcCol', 'v20');
        Observer.Expect('prev', 'Yes');
        Observer.Expect('prevShown', '19');
        Observer.Expect('prevLog', '5:R19;R19;F19;C19;F19');
        Observer.Verify();
    end;

    [Test]
    procedure NoInsert_OpenEdit_21Rows_Last()
    var
        P: TestPage "LOF Edit NoIns";
    begin
        Initialize(21);
        P.OpenEdit();
        Observer.Observe('open', Log.Take());
        Observer.Observe('last', Format(P.Last()));
        Observer.Observe('lastShown', P.Id.Value());
        Observer.Observe('lastLog', Log.Take());
        Observer.Observe('colCalcCol', P.CalcCol.Value());
        Observer.Observe('prev', Format(P.Previous()));
        Observer.Observe('prevShown', P.Id.Value());
        Observer.Observe('prevLog', Log.Take());
        P.Close();
        Observer.Expect('open', '45:R1;F1;R2;F2;R3;F3;R4;F4;R5;F5;R6;F6;R7;F7;R8;F8;R9;F9;R10;F10;R11;F11;R12;F12;R13;F13;R14;F14;R15;F15;R16;F16;R17;F17;R18;F18;R19;F19;R20;F20;R1;R1;F1;C1;F1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('lastShown', '21');
        Observer.Expect('lastLog', '7:R20;R21;F21;R21;F21;C21;F21');
        Observer.Expect('colCalcCol', 'v21');
        Observer.Expect('prev', 'Yes');
        Observer.Expect('prevShown', '20');
        Observer.Expect('prevLog', '5:R20;R20;F20;C20;F20');
        Observer.Verify();
    end;

    [Test]
    procedure NoInsert_OpenEdit_41Rows_Last()
    var
        P: TestPage "LOF Edit NoIns";
    begin
        Initialize(41);
        P.OpenEdit();
        Observer.Observe('open', Log.Take());
        Observer.Observe('last', Format(P.Last()));
        Observer.Observe('lastShown', P.Id.Value());
        Observer.Observe('lastLog', Log.Take());
        Observer.Observe('colCalcCol', P.CalcCol.Value());
        Observer.Observe('prev', Format(P.Previous()));
        Observer.Observe('prevShown', P.Id.Value());
        Observer.Observe('prevLog', Log.Take());
        P.Close();
        Observer.Expect('open', '45:R1;F1;R2;F2;R3;F3;R4;F4;R5;F5;R6;F6;R7;F7;R8;F8;R9;F9;R10;F10;R11;F11;R12;F12;R13;F13;R14;F14;R15;F15;R16;F16;R17;F17;R18;F18;R19;F19;R20;F20;R1;R1;F1;C1;F1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('lastShown', '41');
        Observer.Expect('lastLog', '47:R20;R21;F21;R22;F22;R23;F23;R24;F24;R25;F25;R26;F26;R27;F27;R28;F28;R29;F29;R30;F30;R31;F31;R32;F32;R33;F33;R34;F34;R35;F35;R36;F36;R37;F37;R38;F38;R39;F39;R40;F40;R41;F41;R41;F41;C41;F41');
        Observer.Expect('colCalcCol', 'v41');
        Observer.Expect('prev', 'Yes');
        Observer.Expect('prevShown', '40');
        Observer.Expect('prevLog', '5:R40;R40;F40;C40;F40');
        Observer.Verify();
    end;

    [Test]
    procedure NotEditable_OpenEdit_20Rows_Last()
    var
        P: TestPage "LOF Edit NotEd";
    begin
        Initialize(20);
        P.OpenEdit();
        Observer.Observe('open', Log.Take());
        Observer.Observe('last', Format(P.Last()));
        Observer.Observe('lastShown', P.Id.Value());
        Observer.Observe('lastLog', Log.Take());
        Observer.Observe('colCalcCol', P.CalcCol.Value());
        Observer.Observe('prev', Format(P.Previous()));
        Observer.Observe('prevShown', P.Id.Value());
        Observer.Observe('prevLog', Log.Take());
        P.Close();
        Observer.Expect('open', '45:R1;F1;R2;F2;R3;F3;R4;F4;R5;F5;R6;F6;R7;F7;R8;F8;R9;F9;R10;F10;R11;F11;R12;F12;R13;F13;R14;F14;R15;F15;R16;F16;R17;F17;R18;F18;R19;F19;R20;F20;R1;R1;F1;C1;F1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('lastShown', '20');
        Observer.Expect('lastLog', '5:R20;R20;F20;C20;F20');
        Observer.Expect('colCalcCol', 'v20');
        Observer.Expect('prev', 'Yes');
        Observer.Expect('prevShown', '19');
        Observer.Expect('prevLog', '5:R19;R19;F19;C19;F19');
        Observer.Verify();
    end;

    [Test]
    procedure NotEditable_OpenEdit_21Rows_Last()
    var
        P: TestPage "LOF Edit NotEd";
    begin
        Initialize(21);
        P.OpenEdit();
        Observer.Observe('open', Log.Take());
        Observer.Observe('last', Format(P.Last()));
        Observer.Observe('lastShown', P.Id.Value());
        Observer.Observe('lastLog', Log.Take());
        Observer.Observe('colCalcCol', P.CalcCol.Value());
        Observer.Observe('prev', Format(P.Previous()));
        Observer.Observe('prevShown', P.Id.Value());
        Observer.Observe('prevLog', Log.Take());
        P.Close();
        Observer.Expect('open', '45:R1;F1;R2;F2;R3;F3;R4;F4;R5;F5;R6;F6;R7;F7;R8;F8;R9;F9;R10;F10;R11;F11;R12;F12;R13;F13;R14;F14;R15;F15;R16;F16;R17;F17;R18;F18;R19;F19;R20;F20;R1;R1;F1;C1;F1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('lastShown', '21');
        Observer.Expect('lastLog', '7:R20;R21;F21;R21;F21;C21;F21');
        Observer.Expect('colCalcCol', 'v21');
        Observer.Expect('prev', 'Yes');
        Observer.Expect('prevShown', '20');
        Observer.Expect('prevLog', '5:R20;R20;F20;C20;F20');
        Observer.Verify();
    end;

    [Test]
    procedure NotEditable_OpenEdit_41Rows_Last()
    var
        P: TestPage "LOF Edit NotEd";
    begin
        Initialize(41);
        P.OpenEdit();
        Observer.Observe('open', Log.Take());
        Observer.Observe('last', Format(P.Last()));
        Observer.Observe('lastShown', P.Id.Value());
        Observer.Observe('lastLog', Log.Take());
        Observer.Observe('colCalcCol', P.CalcCol.Value());
        Observer.Observe('prev', Format(P.Previous()));
        Observer.Observe('prevShown', P.Id.Value());
        Observer.Observe('prevLog', Log.Take());
        P.Close();
        Observer.Expect('open', '45:R1;F1;R2;F2;R3;F3;R4;F4;R5;F5;R6;F6;R7;F7;R8;F8;R9;F9;R10;F10;R11;F11;R12;F12;R13;F13;R14;F14;R15;F15;R16;F16;R17;F17;R18;F18;R19;F19;R20;F20;R1;R1;F1;C1;F1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('lastShown', '41');
        Observer.Expect('lastLog', '47:R20;R21;F21;R22;F22;R23;F23;R24;F24;R25;F25;R26;F26;R27;F27;R28;F28;R29;F29;R30;F30;R31;F31;R32;F32;R33;F33;R34;F34;R35;F35;R36;F36;R37;F37;R38;F38;R39;F39;R40;F40;R41;F41;R41;F41;C41;F41');
        Observer.Expect('colCalcCol', 'v41');
        Observer.Expect('prev', 'Yes');
        Observer.Expect('prevShown', '40');
        Observer.Expect('prevLog', '5:R40;R40;F40;C40;F40');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('LastOk')]
    procedure LookupNotEditable_20Rows_Last()
    var
        Pg: Page "LOF Edit Fn";
    begin
        Initialize(20);
        Pg.Editable(false);
        Pg.LookupMode(true);
        Pg.RunModal();
        Observer.Expect('editable', 'No');
        Observer.Expect('open', '45:R1;F1;R2;F2;R3;F3;R4;F4;R5;F5;R6;F6;R7;F7;R8;F8;R9;F9;R10;F10;R11;F11;R12;F12;R13;F13;R14;F14;R15;F15;R16;F16;R17;F17;R18;F18;R19;F19;R20;F20;R1;R1;F1;C1;F1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('lastShown', '20');
        Observer.Expect('lastLog', '5:R20;R20;F20;C20;F20');
        Observer.Expect('colCalcCol', 'v20');
        Observer.Expect('prev', 'Yes');
        Observer.Expect('prevShown', '19');
        Observer.Expect('prevLog', '5:R19;R19;F19;C19;F19');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('LastOk')]
    procedure LookupNotEditable_21Rows_Last()
    var
        Pg: Page "LOF Edit Fn";
    begin
        Initialize(21);
        Pg.Editable(false);
        Pg.LookupMode(true);
        Pg.RunModal();
        Observer.Expect('editable', 'No');
        Observer.Expect('open', '45:R1;F1;R2;F2;R3;F3;R4;F4;R5;F5;R6;F6;R7;F7;R8;F8;R9;F9;R10;F10;R11;F11;R12;F12;R13;F13;R14;F14;R15;F15;R16;F16;R17;F17;R18;F18;R19;F19;R20;F20;R1;R1;F1;C1;F1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('lastShown', '21');
        Observer.Expect('lastLog', '7:R20;R21;F21;R21;F21;C21;F21');
        Observer.Expect('colCalcCol', 'v21');
        Observer.Expect('prev', 'Yes');
        Observer.Expect('prevShown', '20');
        Observer.Expect('prevLog', '5:R20;R20;F20;C20;F20');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('LastOk')]
    procedure LookupNotEditable_41Rows_Last()
    var
        Pg: Page "LOF Edit Fn";
    begin
        Initialize(41);
        Pg.Editable(false);
        Pg.LookupMode(true);
        Pg.RunModal();
        Observer.Expect('editable', 'No');
        Observer.Expect('open', '45:R1;F1;R2;F2;R3;F3;R4;F4;R5;F5;R6;F6;R7;F7;R8;F8;R9;F9;R10;F10;R11;F11;R12;F12;R13;F13;R14;F14;R15;F15;R16;F16;R17;F17;R18;F18;R19;F19;R20;F20;R1;R1;F1;C1;F1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('lastShown', '41');
        Observer.Expect('lastLog', '47:R20;R21;F21;R22;F22;R23;F23;R24;F24;R25;F25;R26;F26;R27;F27;R28;F28;R29;F29;R30;F30;R31;F31;R32;F32;R33;F33;R34;F34;R35;F35;R36;F36;R37;F37;R38;F38;R39;F39;R40;F40;R41;F41;R41;F41;C41;F41');
        Observer.Expect('colCalcCol', 'v41');
        Observer.Expect('prev', 'Yes');
        Observer.Expect('prevShown', '40');
        Observer.Expect('prevLog', '5:R40;R40;F40;C40;F40');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure LastOk(var P: TestPage "LOF Edit Fn")
    begin
        Observer.Observe('editable', Format(P.Editable()));
        Observer.Observe('open', Log.Take());
        Observer.Observe('last', Format(P.Last()));
        Observer.Observe('lastShown', P.Id.Value());
        Observer.Observe('lastLog', Log.Take());
        Observer.Observe('colCalcCol', P.CalcCol.Value());
        Observer.Observe('prev', Format(P.Previous()));
        Observer.Observe('prevShown', P.Id.Value());
        Observer.Observe('prevLog', Log.Take());
        P.OK().Invoke();
    end;
}
