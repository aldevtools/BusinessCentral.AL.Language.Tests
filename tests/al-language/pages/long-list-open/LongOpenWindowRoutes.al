// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testpage/testpage-last-method
// Scope: in-scope (Cloud). TestPage.
// local object: lookup variable and find page at 20, 21, 100 rows; editable find list with OpenEdit and no OnNewRecord at 20, 21, 41 rows, with and without function column (ids 85577-85582)
// Fixtures used: Probe Observer (codeunit 69160); own objects as listed
// Probe (al-runtime-rs issue 6924 / PR 10984 review round 1): Last() after OpenView / OpenEdit / lookup variable. Log: R OnAfterGetRecord, C OnAfterGetCurrRecord, F/X function column, E extension row trigger, F(..)/N(..) find triggers.
// Result (27.5, 28.5 and 29.0, identical): see the Expect lines; the editable find list runs F0;C0;F0 (C0 without column) after N(1)=0 and before the last row's F(=).
// CLAIM: The editable find list runs F0;C0;F0 after N(1)=0 and before the last row's F(=). The walks of the other tests of this file (lookup variable and find page at 20, 21 and 100 rows; editable find list with and without function column at 20, 21 and 41 rows) are in their Expect lines and are not summarized here.
// BC versions: 27, 28, 29

codeunit 85577 "LOF Win Log"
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

page 85578 "LOF Win Fn"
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
        Log: Codeunit "LOF Win Log";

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

page 85579 "LOF Win Find"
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
        Log: Codeunit "LOF Win Log";

    trigger OnAfterGetRecord()
    begin
        Log.Add('R' + Format(Rec.Id));
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('C' + Format(Rec.Id));
    end;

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

    local procedure Calc(): Text
    begin
        Log.Add('F' + Format(Rec.Id));
        exit('v' + Format(Rec.Id));
    end;
}

page 85580 "LOF Win EditFindFn"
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
        Log: Codeunit "LOF Win Log";

    trigger OnAfterGetRecord()
    begin
        Log.Add('R' + Format(Rec.Id));
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('C' + Format(Rec.Id));
    end;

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

    local procedure Calc(): Text
    begin
        Log.Add('F' + Format(Rec.Id));
        exit('v' + Format(Rec.Id));
    end;
}

page 85581 "LOF Win EditFind"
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
                field(Name; Rec.Name) { ApplicationArea = All; }
            }
        }
    }

    var
        Log: Codeunit "LOF Win Log";

    trigger OnAfterGetRecord()
    begin
        Log.Add('R' + Format(Rec.Id));
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('C' + Format(Rec.Id));
    end;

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
}

codeunit 85582 "LOF Win Tests"
{
    Subtype = Test;
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LOF Win Log";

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
    [HandlerFunctions('FnLastOk')]
    procedure FnPage_LookupVar_20Rows_Last()
    var
        Pg: Page "LOF Win Fn";
    begin
        Initialize(20);
        Pg.LookupMode(true);
        Pg.RunModal();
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
    [HandlerFunctions('FnLastOk')]
    procedure FnPage_LookupVar_21Rows_Last()
    var
        Pg: Page "LOF Win Fn";
    begin
        Initialize(21);
        Pg.LookupMode(true);
        Pg.RunModal();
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
    [HandlerFunctions('FnLastOk')]
    procedure FnPage_LookupVar_100Rows_Last()
    var
        Pg: Page "LOF Win Fn";
    begin
        Initialize(100);
        Pg.LookupMode(true);
        Pg.RunModal();
        Observer.Expect('open', '45:R1;F1;R2;F2;R3;F3;R4;F4;R5;F5;R6;F6;R7;F7;R8;F8;R9;F9;R10;F10;R11;F11;R12;F12;R13;F13;R14;F14;R15;F15;R16;F16;R17;F17;R18;F18;R19;F19;R20;F20;R1;R1;F1;C1;F1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('lastShown', '100');
        Observer.Expect('lastLog', '165:R20;R21;F21;R22;F22;R23;F23;R24;F24;R25;F25;R26;F26;R27;F27;R28;F28;R29;F29;R30;F30;R31;F31;R32;F32;R33;F33;R34;F34;R35;F35;R36;F36;R37;F37;R38;F38;R39;F39;R40;F40;R41;F41;R42;F42;R43;F43;R44;F44;R45;F45;R46;F46;R47;F47;R48;F48;R49;F49;R50;F50;R51;F51;R52;F52;R53;F53;R54;F54;R55;F55;R56;F56;R57;F57;R58;F58;R59;F59;R60;F60;R61;F61;R62;F62;R63;F63;R64;F64;R65;F65;R66;F66;R67;F67;R68;F68;R69;F69;R70;F70;R71;F71;R72;F72;R73;F73;R74;F74;R75;F75;R76;F76;R77;F77;R78;F78;R79;F79;R80;F80;R81;F81;R82;F82;R83;F83;R84;F84;R85;F85;R86;F86;R87;F87;R88;F88;R89;F89;R90;F90;R91;F91;R92;F92;R93;F93;R94;F94;R95;F95;R96;F96;R97;F97;R98;F98;R99;F99;R100;F100;R100;F100;C100;F100');
        Observer.Expect('colCalcCol', 'v100');
        Observer.Expect('prev', 'Yes');
        Observer.Expect('prevShown', '99');
        Observer.Expect('prevLog', '5:R99;R99;F99;C99;F99');
        Observer.Verify();
    end;

    [Test]
    procedure FindPage_OpenView_20Rows_Last()
    var
        P: TestPage "LOF Win Find";
    begin
        Initialize(20);
        P.OpenView();
        Observer.Observe('open', Log.Take());
        Observer.Observe('last', Format(P.Last()));
        Observer.Observe('lastShown', P.Id.Value());
        Observer.Observe('lastLog', Log.Take());
        Observer.Observe('colCalcCol', P.CalcCol.Value());
        Observer.Observe('prev', Format(P.Previous()));
        Observer.Observe('prevShown', P.Id.Value());
        Observer.Observe('prevLog', Log.Take());
        P.Close();
        Observer.Expect('open', '67:F(=><)=Yes;R1;F1;N(1)=1;R2;F2;N(1)=1;R3;F3;N(1)=1;R4;F4;N(1)=1;R5;F5;N(1)=1;R6;F6;N(1)=1;R7;F7;N(1)=1;R8;F8;N(1)=1;R9;F9;N(1)=1;R10;F10;N(1)=1;R11;F11;N(1)=1;R12;F12;N(1)=1;R13;F13;N(1)=1;R14;F14;N(1)=1;R15;F15;N(1)=1;R16;F16;N(1)=1;R17;F17;N(1)=1;R18;F18;N(1)=1;R19;F19;N(1)=1;R20;F20;R1;N(-1)=0;F(=)=Yes;R1;F1;C1;F1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('lastShown', '20');
        Observer.Expect('lastLog', '8:R20;N(1)=0;R20;F(=)=Yes;R20;F20;C20;F20');
        Observer.Expect('colCalcCol', 'v20');
        Observer.Expect('prev', 'Yes');
        Observer.Expect('prevShown', '19');
        Observer.Expect('prevLog', '6:R19;F(=)=Yes;R19;F19;C19;F19');
        Observer.Verify();
    end;

    [Test]
    procedure FindPage_OpenView_21Rows_Last()
    var
        P: TestPage "LOF Win Find";
    begin
        Initialize(21);
        P.OpenView();
        Observer.Observe('open', Log.Take());
        Observer.Observe('last', Format(P.Last()));
        Observer.Observe('lastShown', P.Id.Value());
        Observer.Observe('lastLog', Log.Take());
        Observer.Observe('colCalcCol', P.CalcCol.Value());
        Observer.Observe('prev', Format(P.Previous()));
        Observer.Observe('prevShown', P.Id.Value());
        Observer.Observe('prevLog', Log.Take());
        P.Close();
        Observer.Expect('open', '67:F(=><)=Yes;R1;F1;N(1)=1;R2;F2;N(1)=1;R3;F3;N(1)=1;R4;F4;N(1)=1;R5;F5;N(1)=1;R6;F6;N(1)=1;R7;F7;N(1)=1;R8;F8;N(1)=1;R9;F9;N(1)=1;R10;F10;N(1)=1;R11;F11;N(1)=1;R12;F12;N(1)=1;R13;F13;N(1)=1;R14;F14;N(1)=1;R15;F15;N(1)=1;R16;F16;N(1)=1;R17;F17;N(1)=1;R18;F18;N(1)=1;R19;F19;N(1)=1;R20;F20;R1;N(-1)=0;F(=)=Yes;R1;F1;C1;F1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('lastShown', '21');
        Observer.Expect('lastLog', '10:R20;N(1)=1;R21;F21;N(1)=0;F(=)=Yes;R21;F21;C21;F21');
        Observer.Expect('colCalcCol', 'v21');
        Observer.Expect('prev', 'Yes');
        Observer.Expect('prevShown', '20');
        Observer.Expect('prevLog', '6:R20;F(=)=Yes;R20;F20;C20;F20');
        Observer.Verify();
    end;

    [Test]
    procedure FindPage_OpenView_100Rows_Last()
    var
        P: TestPage "LOF Win Find";
    begin
        Initialize(100);
        P.OpenView();
        Observer.Observe('open', Log.Take());
        Observer.Observe('last', Format(P.Last()));
        Observer.Observe('lastShown', P.Id.Value());
        Observer.Observe('lastLog', Log.Take());
        Observer.Observe('colCalcCol', P.CalcCol.Value());
        Observer.Observe('prev', Format(P.Previous()));
        Observer.Observe('prevShown', P.Id.Value());
        Observer.Observe('prevLog', Log.Take());
        P.Close();
        Observer.Expect('open', '67:F(=><)=Yes;R1;F1;N(1)=1;R2;F2;N(1)=1;R3;F3;N(1)=1;R4;F4;N(1)=1;R5;F5;N(1)=1;R6;F6;N(1)=1;R7;F7;N(1)=1;R8;F8;N(1)=1;R9;F9;N(1)=1;R10;F10;N(1)=1;R11;F11;N(1)=1;R12;F12;N(1)=1;R13;F13;N(1)=1;R14;F14;N(1)=1;R15;F15;N(1)=1;R16;F16;N(1)=1;R17;F17;N(1)=1;R18;F18;N(1)=1;R19;F19;N(1)=1;R20;F20;R1;N(-1)=0;F(=)=Yes;R1;F1;C1;F1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('lastShown', '100');
        Observer.Expect('lastLog', '247:R20;N(1)=1;R21;F21;N(1)=1;R22;F22;N(1)=1;R23;F23;N(1)=1;R24;F24;N(1)=1;R25;F25;N(1)=1;R26;F26;N(1)=1;R27;F27;N(1)=1;R28;F28;N(1)=1;R29;F29;N(1)=1;R30;F30;N(1)=1;R31;F31;N(1)=1;R32;F32;N(1)=1;R33;F33;N(1)=1;R34;F34;N(1)=1;R35;F35;N(1)=1;R36;F36;N(1)=1;R37;F37;N(1)=1;R38;F38;N(1)=1;R39;F39;N(1)=1;R40;F40;N(1)=1;R41;F41;N(1)=1;R42;F42;N(1)=1;R43;F43;N(1)=1;R44;F44;N(1)=1;R45;F45;N(1)=1;R46;F46;N(1)=1;R47;F47;N(1)=1;R48;F48;N(1)=1;R49;F49;N(1)=1;R50;F50;N(1)=1;R51;F51;N(1)=1;R52;F52;N(1)=1;R53;F53;N(1)=1;R54;F54;N(1)=1;R55;F55;N(1)=1;R56;F56;N(1)=1;R57;F57;N(1)=1;R58;F58;N(1)=1;R59;F59;N(1)=1;R60;F60;N(1)=1;R61;F61;N(1)=1;R62;F62;N(1)=1;R63;F63;N(1)=1;R64;F64;N(1)=1;R65;F65;N(1)=1;R66;F66;N(1)=1;R67;F67;N(1)=1;R68;F68;N(1)=1;R69;F69;N(1)=1;R70;F70;N(1)=1;R71;F71;N(1)=1;R72;F72;N(1)=1;R73;F73;N(1)=1;R74;F74;N(1)=1;R75;F75;N(1)=1;R76;F76;N(1)=1;R77;F77;N(1)=1;R78;F78;N(1)=1;R79;F79;N(1)=1;R80;F80;N(1)=1;R81;F81;N(1)=1;R82;F82;N(1)=1;R83;F83;N(1)=1;R84;F84;N(1)=1;R85;F85;N(1)=1;R86;F86;N(1)=1;R87;F87;N(1)=1;R88;F88;N(1)=1;R89;F89;N(1)=1;R90;F90;N(1)=1;R91;F91;N(1)=1;R92;F92;N(1)=1;R93;F93;N(1)=1;R94;F94;N(1)=1;R95;F95;N(1)=1;R96;F96;N(1)=1;R97;F97;N(1)=1;R98;F98;N(1)=1;R99;F99;N(1)=1;R100;F100;N(1)=0;F(=)=Yes;R100;F100;C100;F100');
        Observer.Expect('colCalcCol', 'v100');
        Observer.Expect('prev', 'Yes');
        Observer.Expect('prevShown', '99');
        Observer.Expect('prevLog', '6:R99;F(=)=Yes;R99;F99;C99;F99');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('FindLastOk')]
    procedure FindPage_LookupVar_20Rows_Last()
    var
        Pg: Page "LOF Win Find";
    begin
        Initialize(20);
        Pg.LookupMode(true);
        Pg.RunModal();
        Observer.Expect('open', '67:F(=>)=Yes;R1;F1;N(1)=1;R2;F2;N(1)=1;R3;F3;N(1)=1;R4;F4;N(1)=1;R5;F5;N(1)=1;R6;F6;N(1)=1;R7;F7;N(1)=1;R8;F8;N(1)=1;R9;F9;N(1)=1;R10;F10;N(1)=1;R11;F11;N(1)=1;R12;F12;N(1)=1;R13;F13;N(1)=1;R14;F14;N(1)=1;R15;F15;N(1)=1;R16;F16;N(1)=1;R17;F17;N(1)=1;R18;F18;N(1)=1;R19;F19;N(1)=1;R20;F20;R1;N(-1)=0;F(=)=Yes;R1;F1;C1;F1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('lastShown', '20');
        Observer.Expect('lastLog', '8:R20;N(1)=0;R20;F(=)=Yes;R20;F20;C20;F20');
        Observer.Expect('colCalcCol', 'v20');
        Observer.Expect('prev', 'Yes');
        Observer.Expect('prevShown', '19');
        Observer.Expect('prevLog', '6:R19;F(=)=Yes;R19;F19;C19;F19');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('FindLastOk')]
    procedure FindPage_LookupVar_21Rows_Last()
    var
        Pg: Page "LOF Win Find";
    begin
        Initialize(21);
        Pg.LookupMode(true);
        Pg.RunModal();
        Observer.Expect('open', '67:F(=>)=Yes;R1;F1;N(1)=1;R2;F2;N(1)=1;R3;F3;N(1)=1;R4;F4;N(1)=1;R5;F5;N(1)=1;R6;F6;N(1)=1;R7;F7;N(1)=1;R8;F8;N(1)=1;R9;F9;N(1)=1;R10;F10;N(1)=1;R11;F11;N(1)=1;R12;F12;N(1)=1;R13;F13;N(1)=1;R14;F14;N(1)=1;R15;F15;N(1)=1;R16;F16;N(1)=1;R17;F17;N(1)=1;R18;F18;N(1)=1;R19;F19;N(1)=1;R20;F20;R1;N(-1)=0;F(=)=Yes;R1;F1;C1;F1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('lastShown', '21');
        Observer.Expect('lastLog', '10:R20;N(1)=1;R21;F21;N(1)=0;F(=)=Yes;R21;F21;C21;F21');
        Observer.Expect('colCalcCol', 'v21');
        Observer.Expect('prev', 'Yes');
        Observer.Expect('prevShown', '20');
        Observer.Expect('prevLog', '6:R20;F(=)=Yes;R20;F20;C20;F20');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('FindLastOk')]
    procedure FindPage_LookupVar_100Rows_Last()
    var
        Pg: Page "LOF Win Find";
    begin
        Initialize(100);
        Pg.LookupMode(true);
        Pg.RunModal();
        Observer.Expect('open', '67:F(=>)=Yes;R1;F1;N(1)=1;R2;F2;N(1)=1;R3;F3;N(1)=1;R4;F4;N(1)=1;R5;F5;N(1)=1;R6;F6;N(1)=1;R7;F7;N(1)=1;R8;F8;N(1)=1;R9;F9;N(1)=1;R10;F10;N(1)=1;R11;F11;N(1)=1;R12;F12;N(1)=1;R13;F13;N(1)=1;R14;F14;N(1)=1;R15;F15;N(1)=1;R16;F16;N(1)=1;R17;F17;N(1)=1;R18;F18;N(1)=1;R19;F19;N(1)=1;R20;F20;R1;N(-1)=0;F(=)=Yes;R1;F1;C1;F1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('lastShown', '100');
        Observer.Expect('lastLog', '247:R20;N(1)=1;R21;F21;N(1)=1;R22;F22;N(1)=1;R23;F23;N(1)=1;R24;F24;N(1)=1;R25;F25;N(1)=1;R26;F26;N(1)=1;R27;F27;N(1)=1;R28;F28;N(1)=1;R29;F29;N(1)=1;R30;F30;N(1)=1;R31;F31;N(1)=1;R32;F32;N(1)=1;R33;F33;N(1)=1;R34;F34;N(1)=1;R35;F35;N(1)=1;R36;F36;N(1)=1;R37;F37;N(1)=1;R38;F38;N(1)=1;R39;F39;N(1)=1;R40;F40;N(1)=1;R41;F41;N(1)=1;R42;F42;N(1)=1;R43;F43;N(1)=1;R44;F44;N(1)=1;R45;F45;N(1)=1;R46;F46;N(1)=1;R47;F47;N(1)=1;R48;F48;N(1)=1;R49;F49;N(1)=1;R50;F50;N(1)=1;R51;F51;N(1)=1;R52;F52;N(1)=1;R53;F53;N(1)=1;R54;F54;N(1)=1;R55;F55;N(1)=1;R56;F56;N(1)=1;R57;F57;N(1)=1;R58;F58;N(1)=1;R59;F59;N(1)=1;R60;F60;N(1)=1;R61;F61;N(1)=1;R62;F62;N(1)=1;R63;F63;N(1)=1;R64;F64;N(1)=1;R65;F65;N(1)=1;R66;F66;N(1)=1;R67;F67;N(1)=1;R68;F68;N(1)=1;R69;F69;N(1)=1;R70;F70;N(1)=1;R71;F71;N(1)=1;R72;F72;N(1)=1;R73;F73;N(1)=1;R74;F74;N(1)=1;R75;F75;N(1)=1;R76;F76;N(1)=1;R77;F77;N(1)=1;R78;F78;N(1)=1;R79;F79;N(1)=1;R80;F80;N(1)=1;R81;F81;N(1)=1;R82;F82;N(1)=1;R83;F83;N(1)=1;R84;F84;N(1)=1;R85;F85;N(1)=1;R86;F86;N(1)=1;R87;F87;N(1)=1;R88;F88;N(1)=1;R89;F89;N(1)=1;R90;F90;N(1)=1;R91;F91;N(1)=1;R92;F92;N(1)=1;R93;F93;N(1)=1;R94;F94;N(1)=1;R95;F95;N(1)=1;R96;F96;N(1)=1;R97;F97;N(1)=1;R98;F98;N(1)=1;R99;F99;N(1)=1;R100;F100;N(1)=0;F(=)=Yes;R100;F100;C100;F100');
        Observer.Expect('colCalcCol', 'v100');
        Observer.Expect('prev', 'Yes');
        Observer.Expect('prevShown', '99');
        Observer.Expect('prevLog', '6:R99;F(=)=Yes;R99;F99;C99;F99');
        Observer.Verify();
    end;

    [Test]
    procedure EditFindFn_OpenEdit_20Rows_Last()
    var
        P: TestPage "LOF Win EditFindFn";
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
        Observer.Expect('open', '67:F(=><)=Yes;R1;F1;N(1)=1;R2;F2;N(1)=1;R3;F3;N(1)=1;R4;F4;N(1)=1;R5;F5;N(1)=1;R6;F6;N(1)=1;R7;F7;N(1)=1;R8;F8;N(1)=1;R9;F9;N(1)=1;R10;F10;N(1)=1;R11;F11;N(1)=1;R12;F12;N(1)=1;R13;F13;N(1)=1;R14;F14;N(1)=1;R15;F15;N(1)=1;R16;F16;N(1)=1;R17;F17;N(1)=1;R18;F18;N(1)=1;R19;F19;N(1)=1;R20;F20;R1;N(-1)=0;F(=)=Yes;R1;F1;C1;F1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('lastShown', '20');
        Observer.Expect('lastLog', '11:R20;N(1)=0;F0;C0;F0;R20;F(=)=Yes;R20;F20;C20;F20');
        Observer.Expect('colCalcCol', 'v20');
        Observer.Expect('prev', 'Yes');
        Observer.Expect('prevShown', '19');
        Observer.Expect('prevLog', '6:R19;F(=)=Yes;R19;F19;C19;F19');
        Observer.Verify();
    end;

    [Test]
    procedure EditFindFn_OpenEdit_21Rows_Last()
    var
        P: TestPage "LOF Win EditFindFn";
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
        Observer.Expect('open', '67:F(=><)=Yes;R1;F1;N(1)=1;R2;F2;N(1)=1;R3;F3;N(1)=1;R4;F4;N(1)=1;R5;F5;N(1)=1;R6;F6;N(1)=1;R7;F7;N(1)=1;R8;F8;N(1)=1;R9;F9;N(1)=1;R10;F10;N(1)=1;R11;F11;N(1)=1;R12;F12;N(1)=1;R13;F13;N(1)=1;R14;F14;N(1)=1;R15;F15;N(1)=1;R16;F16;N(1)=1;R17;F17;N(1)=1;R18;F18;N(1)=1;R19;F19;N(1)=1;R20;F20;R1;N(-1)=0;F(=)=Yes;R1;F1;C1;F1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('lastShown', '21');
        Observer.Expect('lastLog', '14:R20;N(1)=1;R21;F21;N(1)=0;F0;C0;F0;R21;F(=)=Yes;R21;F21;C21;F21');
        Observer.Expect('colCalcCol', 'v21');
        Observer.Expect('prev', 'Yes');
        Observer.Expect('prevShown', '20');
        Observer.Expect('prevLog', '6:R20;F(=)=Yes;R20;F20;C20;F20');
        Observer.Verify();
    end;

    [Test]
    procedure EditFindFn_OpenEdit_41Rows_Last()
    var
        P: TestPage "LOF Win EditFindFn";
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
        Observer.Expect('open', '67:F(=><)=Yes;R1;F1;N(1)=1;R2;F2;N(1)=1;R3;F3;N(1)=1;R4;F4;N(1)=1;R5;F5;N(1)=1;R6;F6;N(1)=1;R7;F7;N(1)=1;R8;F8;N(1)=1;R9;F9;N(1)=1;R10;F10;N(1)=1;R11;F11;N(1)=1;R12;F12;N(1)=1;R13;F13;N(1)=1;R14;F14;N(1)=1;R15;F15;N(1)=1;R16;F16;N(1)=1;R17;F17;N(1)=1;R18;F18;N(1)=1;R19;F19;N(1)=1;R20;F20;R1;N(-1)=0;F(=)=Yes;R1;F1;C1;F1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('lastShown', '41');
        Observer.Expect('lastLog', '74:R20;N(1)=1;R21;F21;N(1)=1;R22;F22;N(1)=1;R23;F23;N(1)=1;R24;F24;N(1)=1;R25;F25;N(1)=1;R26;F26;N(1)=1;R27;F27;N(1)=1;R28;F28;N(1)=1;R29;F29;N(1)=1;R30;F30;N(1)=1;R31;F31;N(1)=1;R32;F32;N(1)=1;R33;F33;N(1)=1;R34;F34;N(1)=1;R35;F35;N(1)=1;R36;F36;N(1)=1;R37;F37;N(1)=1;R38;F38;N(1)=1;R39;F39;N(1)=1;R40;F40;N(1)=1;R41;F41;N(1)=0;F0;C0;F0;R41;F(=)=Yes;R41;F41;C41;F41');
        Observer.Expect('colCalcCol', 'v41');
        Observer.Expect('prev', 'Yes');
        Observer.Expect('prevShown', '40');
        Observer.Expect('prevLog', '6:R40;F(=)=Yes;R40;F40;C40;F40');
        Observer.Verify();
    end;

    [Test]
    procedure EditFind_OpenEdit_20Rows_Last()
    var
        P: TestPage "LOF Win EditFind";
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
        P.Close();
        Observer.Expect('open', '45:F(=><)=Yes;R1;N(1)=1;R2;N(1)=1;R3;N(1)=1;R4;N(1)=1;R5;N(1)=1;R6;N(1)=1;R7;N(1)=1;R8;N(1)=1;R9;N(1)=1;R10;N(1)=1;R11;N(1)=1;R12;N(1)=1;R13;N(1)=1;R14;N(1)=1;R15;N(1)=1;R16;N(1)=1;R17;N(1)=1;R18;N(1)=1;R19;N(1)=1;R20;R1;N(-1)=0;F(=)=Yes;R1;C1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('lastShown', '20');
        Observer.Expect('lastLog', '7:R20;N(1)=0;C0;R20;F(=)=Yes;R20;C20');
        Observer.Expect('prev', 'Yes');
        Observer.Expect('prevShown', '19');
        Observer.Expect('prevLog', '4:R19;F(=)=Yes;R19;C19');
        Observer.Verify();
    end;

    [Test]
    procedure EditFind_OpenEdit_21Rows_Last()
    var
        P: TestPage "LOF Win EditFind";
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
        P.Close();
        Observer.Expect('open', '45:F(=><)=Yes;R1;N(1)=1;R2;N(1)=1;R3;N(1)=1;R4;N(1)=1;R5;N(1)=1;R6;N(1)=1;R7;N(1)=1;R8;N(1)=1;R9;N(1)=1;R10;N(1)=1;R11;N(1)=1;R12;N(1)=1;R13;N(1)=1;R14;N(1)=1;R15;N(1)=1;R16;N(1)=1;R17;N(1)=1;R18;N(1)=1;R19;N(1)=1;R20;R1;N(-1)=0;F(=)=Yes;R1;C1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('lastShown', '21');
        Observer.Expect('lastLog', '9:R20;N(1)=1;R21;N(1)=0;C0;R21;F(=)=Yes;R21;C21');
        Observer.Expect('prev', 'Yes');
        Observer.Expect('prevShown', '20');
        Observer.Expect('prevLog', '4:R20;F(=)=Yes;R20;C20');
        Observer.Verify();
    end;

    [Test]
    procedure EditFind_OpenEdit_41Rows_Last()
    var
        P: TestPage "LOF Win EditFind";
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
        P.Close();
        Observer.Expect('open', '45:F(=><)=Yes;R1;N(1)=1;R2;N(1)=1;R3;N(1)=1;R4;N(1)=1;R5;N(1)=1;R6;N(1)=1;R7;N(1)=1;R8;N(1)=1;R9;N(1)=1;R10;N(1)=1;R11;N(1)=1;R12;N(1)=1;R13;N(1)=1;R14;N(1)=1;R15;N(1)=1;R16;N(1)=1;R17;N(1)=1;R18;N(1)=1;R19;N(1)=1;R20;R1;N(-1)=0;F(=)=Yes;R1;C1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('lastShown', '41');
        Observer.Expect('lastLog', '49:R20;N(1)=1;R21;N(1)=1;R22;N(1)=1;R23;N(1)=1;R24;N(1)=1;R25;N(1)=1;R26;N(1)=1;R27;N(1)=1;R28;N(1)=1;R29;N(1)=1;R30;N(1)=1;R31;N(1)=1;R32;N(1)=1;R33;N(1)=1;R34;N(1)=1;R35;N(1)=1;R36;N(1)=1;R37;N(1)=1;R38;N(1)=1;R39;N(1)=1;R40;N(1)=1;R41;N(1)=0;C0;R41;F(=)=Yes;R41;C41');
        Observer.Expect('prev', 'Yes');
        Observer.Expect('prevShown', '40');
        Observer.Expect('prevLog', '4:R40;F(=)=Yes;R40;C40');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure FnLastOk(var P: TestPage "LOF Win Fn")
    begin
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

    [ModalPageHandler]
    procedure FindLastOk(var P: TestPage "LOF Win Find")
    begin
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
