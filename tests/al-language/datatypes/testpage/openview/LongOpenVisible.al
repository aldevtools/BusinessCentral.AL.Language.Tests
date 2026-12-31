// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testpage/testpage-last-method
// Scope: in-scope (Cloud). TestPage.
// local object: function columns with Visible false, Visible = variable, extension columns (ids 85571-85576)
// Fixtures used: Probe Observer (codeunit 69160); own objects as listed
// Probe (al-runtime-rs issue 6924 / PR 10984 review round 1): Last() after OpenView / OpenEdit / lookup variable. Log: R OnAfterGetRecord, C OnAfterGetCurrRecord, F/X function column, E extension row trigger, F(..)/N(..) find triggers.
// Result (27.5, 28.5 and 29.0, identical): a column with static Visible = false is never called; a column with Visible = variable (false, true, or changing per row) is called like a visible one. Reading Visible() of a control with static Visible = false raises TestFieldNotFound ("The field with ID = n is not found on the page."), on a page and on an extension control; a control with Visible = variable is found: a false variable reads No, a true variable reads Yes, a per-row variable read No on both rows of a 3-row list (tests VisibleRead_*).
// CLAIM: A column with static Visible = false is never called, a column with Visible = variable is called like a visible one, and Visible() of a control with static Visible = false raises TestFieldNotFound.
// BC versions: 27, 28, 29

codeunit 85571 "LOF Vis Log"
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

page 85572 "LOF Vis Cols"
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
                field(ColP; CalcP()) { ApplicationArea = All; }
                field(ColH; CalcH()) { ApplicationArea = All; Visible = false; }
                field(ColZ; CalcZ()) { ApplicationArea = All; Visible = HideVar; }
                field(ColT; CalcT()) { ApplicationArea = All; Visible = ShowVar; }
                field(ColW; CalcW()) { ApplicationArea = All; Visible = RowVis; }
                field(Name; Rec.Name) { ApplicationArea = All; }
            }
        }
    }

    var
        Log: Codeunit "LOF Vis Log";
        HideVar: Boolean;
        ShowVar: Boolean;
        RowVis: Boolean;

    trigger OnOpenPage()
    begin
        ShowVar := true;
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Add('R' + Format(Rec.Id));
        RowVis := Rec.Id mod 2 = 0;
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('C' + Format(Rec.Id));
    end;

    local procedure CalcP(): Text
    begin
        Log.Add('P' + Format(Rec.Id));
        exit('v' + Format(Rec.Id));
    end;

    local procedure CalcH(): Text
    begin
        Log.Add('H' + Format(Rec.Id));
        exit('v' + Format(Rec.Id));
    end;

    local procedure CalcZ(): Text
    begin
        Log.Add('Z' + Format(Rec.Id));
        exit('v' + Format(Rec.Id));
    end;

    local procedure CalcT(): Text
    begin
        Log.Add('T' + Format(Rec.Id));
        exit('v' + Format(Rec.Id));
    end;

    local procedure CalcW(): Text
    begin
        Log.Add('W' + Format(Rec.Id));
        exit('v' + Format(Rec.Id));
    end;
}

page 85573 "LOF Vis Only"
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
                field(ColH; CalcH()) { ApplicationArea = All; Visible = false; }
                field(Name; Rec.Name) { ApplicationArea = All; }
            }
        }
    }

    var
        Log: Codeunit "LOF Vis Log";

    trigger OnAfterGetRecord()
    begin
        Log.Add('R' + Format(Rec.Id));
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('C' + Format(Rec.Id));
    end;

    local procedure CalcH(): Text
    begin
        Log.Add('H' + Format(Rec.Id));
        exit('v' + Format(Rec.Id));
    end;
}

page 85574 "LOF Vis ExtBase"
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
                field(Name; Rec.Name) { ApplicationArea = All; }
            }
        }
    }

    var
        Log: Codeunit "LOF Vis Log";

    trigger OnAfterGetRecord()
    begin
        Log.Add('R' + Format(Rec.Id));
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('C' + Format(Rec.Id));
    end;
}

pageextension 85575 "LOF Vis Ext" extends "LOF Vis ExtBase"
{
    layout
    {
        addafter(Name)
        {
            field(ColXH; FnXH()) { ApplicationArea = All; Visible = false; }
            field(ColXZ; FnXZ()) { ApplicationArea = All; Visible = HideVar; }
            field(ColXT; FnXT()) { ApplicationArea = All; Visible = ShowVar; }
            field(ColXP; FnXP()) { ApplicationArea = All; }
        }
    }

    trigger OnOpenPage()
    begin
        ShowVar := true;
    end;

    local procedure FnXH(): Text
    begin
        Log.Add('XH' + Format(Rec.Id));
        exit('x');
    end;

    local procedure FnXZ(): Text
    begin
        Log.Add('XZ' + Format(Rec.Id));
        exit('x');
    end;

    local procedure FnXT(): Text
    begin
        Log.Add('XT' + Format(Rec.Id));
        exit('x');
    end;

    local procedure FnXP(): Text
    begin
        Log.Add('XP' + Format(Rec.Id));
        exit('x');
    end;

    var
        Log: Codeunit "LOF Vis Log";
        HideVar: Boolean;
        ShowVar: Boolean;
}

codeunit 85576 "LOF Vis Tests"
{
    Subtype = Test;
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LOF Vis Log";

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
    procedure Cols_OpenView_20Rows_Last()
    var
        P: TestPage "LOF Vis Cols";
    begin
        Initialize(20);
        P.OpenView();
        Observer.Observe('open', Log.Take());
        Observer.Observe('last', Format(P.Last()));
        Observer.Observe('lastShown', P.Id.Value());
        Observer.Observe('lastLog', Log.Take());
        Observer.Observe('colColP', P.ColP.Value());
        Observer.Observe('prev', Format(P.Previous()));
        Observer.Observe('prevShown', P.Id.Value());
        Observer.Observe('prevLog', Log.Take());
        P.Close();
        Observer.Expect('open', '111:R1;P1;Z1;T1;W1;R2;P2;Z2;T2;W2;R3;P3;Z3;T3;W3;R4;P4;Z4;T4;W4;R5;P5;Z5;T5;W5;R6;P6;Z6;T6;W6;R7;P7;Z7;T7;W7;R8;P8;Z8;T8;W8;R9;P9;Z9;T9;W9;R10;P10;Z10;T10;W10;R11;P11;Z11;T11;W11;R12;P12;Z12;T12;W12;R13;P13;Z13;T13;W13;R14;P14;Z14;T14;W14;R15;P15;Z15;T15;W15;R16;P16;Z16;T16;W16;R17;P17;Z17;T17;W17;R18;P18;Z18;T18;W18;R19;P19;Z19;T19;W19;R20;P20;Z20;T20;W20;R1;R1;P1;Z1;T1;W1;C1;P1;Z1;T1;W1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('lastShown', '20');
        Observer.Expect('lastLog', '11:R20;R20;P20;Z20;T20;W20;C20;P20;Z20;T20;W20');
        Observer.Expect('colColP', 'v20');
        Observer.Expect('prev', 'Yes');
        Observer.Expect('prevShown', '19');
        Observer.Expect('prevLog', '11:R19;R19;P19;Z19;T19;W19;C19;P19;Z19;T19;W19');
        Observer.Verify();
    end;

    [Test]
    procedure Cols_OpenView_21Rows_Last()
    var
        P: TestPage "LOF Vis Cols";
    begin
        Initialize(21);
        P.OpenView();
        Observer.Observe('open', Log.Take());
        Observer.Observe('last', Format(P.Last()));
        Observer.Observe('lastShown', P.Id.Value());
        Observer.Observe('lastLog', Log.Take());
        Observer.Observe('colColP', P.ColP.Value());
        Observer.Observe('prev', Format(P.Previous()));
        Observer.Observe('prevShown', P.Id.Value());
        Observer.Observe('prevLog', Log.Take());
        P.Close();
        Observer.Expect('open', '111:R1;P1;Z1;T1;W1;R2;P2;Z2;T2;W2;R3;P3;Z3;T3;W3;R4;P4;Z4;T4;W4;R5;P5;Z5;T5;W5;R6;P6;Z6;T6;W6;R7;P7;Z7;T7;W7;R8;P8;Z8;T8;W8;R9;P9;Z9;T9;W9;R10;P10;Z10;T10;W10;R11;P11;Z11;T11;W11;R12;P12;Z12;T12;W12;R13;P13;Z13;T13;W13;R14;P14;Z14;T14;W14;R15;P15;Z15;T15;W15;R16;P16;Z16;T16;W16;R17;P17;Z17;T17;W17;R18;P18;Z18;T18;W18;R19;P19;Z19;T19;W19;R20;P20;Z20;T20;W20;R1;R1;P1;Z1;T1;W1;C1;P1;Z1;T1;W1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('lastShown', '21');
        Observer.Expect('lastLog', '16:R20;R21;P21;Z21;T21;W21;R21;P21;Z21;T21;W21;C21;P21;Z21;T21;W21');
        Observer.Expect('colColP', 'v21');
        Observer.Expect('prev', 'Yes');
        Observer.Expect('prevShown', '20');
        Observer.Expect('prevLog', '11:R20;R20;P20;Z20;T20;W20;C20;P20;Z20;T20;W20');
        Observer.Verify();
    end;

    [Test]
    procedure Cols_OpenView_41Rows_Last()
    var
        P: TestPage "LOF Vis Cols";
    begin
        Initialize(41);
        P.OpenView();
        Observer.Observe('open', Log.Take());
        Observer.Observe('last', Format(P.Last()));
        Observer.Observe('lastShown', P.Id.Value());
        Observer.Observe('lastLog', Log.Take());
        Observer.Observe('colColP', P.ColP.Value());
        Observer.Observe('prev', Format(P.Previous()));
        Observer.Observe('prevShown', P.Id.Value());
        Observer.Observe('prevLog', Log.Take());
        P.Close();
        Observer.Expect('open', '111:R1;P1;Z1;T1;W1;R2;P2;Z2;T2;W2;R3;P3;Z3;T3;W3;R4;P4;Z4;T4;W4;R5;P5;Z5;T5;W5;R6;P6;Z6;T6;W6;R7;P7;Z7;T7;W7;R8;P8;Z8;T8;W8;R9;P9;Z9;T9;W9;R10;P10;Z10;T10;W10;R11;P11;Z11;T11;W11;R12;P12;Z12;T12;W12;R13;P13;Z13;T13;W13;R14;P14;Z14;T14;W14;R15;P15;Z15;T15;W15;R16;P16;Z16;T16;W16;R17;P17;Z17;T17;W17;R18;P18;Z18;T18;W18;R19;P19;Z19;T19;W19;R20;P20;Z20;T20;W20;R1;R1;P1;Z1;T1;W1;C1;P1;Z1;T1;W1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('lastShown', '41');
        Observer.Expect('lastLog', '116:R20;R21;P21;Z21;T21;W21;R22;P22;Z22;T22;W22;R23;P23;Z23;T23;W23;R24;P24;Z24;T24;W24;R25;P25;Z25;T25;W25;R26;P26;Z26;T26;W26;R27;P27;Z27;T27;W27;R28;P28;Z28;T28;W28;R29;P29;Z29;T29;W29;R30;P30;Z30;T30;W30;R31;P31;Z31;T31;W31;R32;P32;Z32;T32;W32;R33;P33;Z33;T33;W33;R34;P34;Z34;T34;W34;R35;P35;Z35;T35;W35;R36;P36;Z36;T36;W36;R37;P37;Z37;T37;W37;R38;P38;Z38;T38;W38;R39;P39;Z39;T39;W39;R40;P40;Z40;T40;W40;R41;P41;Z41;T41;W41;R41;P41;Z41;T41;W41;C41;P41;Z41;T41;W41');
        Observer.Expect('colColP', 'v41');
        Observer.Expect('prev', 'Yes');
        Observer.Expect('prevShown', '40');
        Observer.Expect('prevLog', '11:R40;R40;P40;Z40;T40;W40;C40;P40;Z40;T40;W40');
        Observer.Verify();
    end;

    [Test]
    procedure Cols_OpenEdit_41Rows_Last()
    var
        P: TestPage "LOF Vis Cols";
    begin
        Initialize(41);
        P.OpenEdit();
        Observer.Observe('open', Log.Take());
        Observer.Observe('last', Format(P.Last()));
        Observer.Observe('lastShown', P.Id.Value());
        Observer.Observe('lastLog', Log.Take());
        Observer.Observe('colColP', P.ColP.Value());
        Observer.Observe('prev', Format(P.Previous()));
        Observer.Observe('prevShown', P.Id.Value());
        Observer.Observe('prevLog', Log.Take());
        P.Close();
        Observer.Expect('open', '111:R1;P1;Z1;T1;W1;R2;P2;Z2;T2;W2;R3;P3;Z3;T3;W3;R4;P4;Z4;T4;W4;R5;P5;Z5;T5;W5;R6;P6;Z6;T6;W6;R7;P7;Z7;T7;W7;R8;P8;Z8;T8;W8;R9;P9;Z9;T9;W9;R10;P10;Z10;T10;W10;R11;P11;Z11;T11;W11;R12;P12;Z12;T12;W12;R13;P13;Z13;T13;W13;R14;P14;Z14;T14;W14;R15;P15;Z15;T15;W15;R16;P16;Z16;T16;W16;R17;P17;Z17;T17;W17;R18;P18;Z18;T18;W18;R19;P19;Z19;T19;W19;R20;P20;Z20;T20;W20;R1;R1;P1;Z1;T1;W1;C1;P1;Z1;T1;W1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('lastShown', '41');
        Observer.Expect('lastLog', '116:R20;R21;P21;Z21;T21;W21;R22;P22;Z22;T22;W22;R23;P23;Z23;T23;W23;R24;P24;Z24;T24;W24;R25;P25;Z25;T25;W25;R26;P26;Z26;T26;W26;R27;P27;Z27;T27;W27;R28;P28;Z28;T28;W28;R29;P29;Z29;T29;W29;R30;P30;Z30;T30;W30;R31;P31;Z31;T31;W31;R32;P32;Z32;T32;W32;R33;P33;Z33;T33;W33;R34;P34;Z34;T34;W34;R35;P35;Z35;T35;W35;R36;P36;Z36;T36;W36;R37;P37;Z37;T37;W37;R38;P38;Z38;T38;W38;R39;P39;Z39;T39;W39;R40;P40;Z40;T40;W40;R41;P41;Z41;T41;W41;R41;P41;Z41;T41;W41;C41;P41;Z41;T41;W41');
        Observer.Expect('colColP', 'v41');
        Observer.Expect('prev', 'Yes');
        Observer.Expect('prevShown', '40');
        Observer.Expect('prevLog', '11:R40;R40;P40;Z40;T40;W40;C40;P40;Z40;T40;W40');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ColsLastOk')]
    procedure Cols_LookupVar_41Rows_Last()
    var
        Pg: Page "LOF Vis Cols";
    begin
        Initialize(41);
        Pg.LookupMode(true);
        Pg.RunModal();
        Observer.Expect('open', '111:R1;P1;Z1;T1;W1;R2;P2;Z2;T2;W2;R3;P3;Z3;T3;W3;R4;P4;Z4;T4;W4;R5;P5;Z5;T5;W5;R6;P6;Z6;T6;W6;R7;P7;Z7;T7;W7;R8;P8;Z8;T8;W8;R9;P9;Z9;T9;W9;R10;P10;Z10;T10;W10;R11;P11;Z11;T11;W11;R12;P12;Z12;T12;W12;R13;P13;Z13;T13;W13;R14;P14;Z14;T14;W14;R15;P15;Z15;T15;W15;R16;P16;Z16;T16;W16;R17;P17;Z17;T17;W17;R18;P18;Z18;T18;W18;R19;P19;Z19;T19;W19;R20;P20;Z20;T20;W20;R1;R1;P1;Z1;T1;W1;C1;P1;Z1;T1;W1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('lastShown', '41');
        Observer.Expect('lastLog', '116:R20;R21;P21;Z21;T21;W21;R22;P22;Z22;T22;W22;R23;P23;Z23;T23;W23;R24;P24;Z24;T24;W24;R25;P25;Z25;T25;W25;R26;P26;Z26;T26;W26;R27;P27;Z27;T27;W27;R28;P28;Z28;T28;W28;R29;P29;Z29;T29;W29;R30;P30;Z30;T30;W30;R31;P31;Z31;T31;W31;R32;P32;Z32;T32;W32;R33;P33;Z33;T33;W33;R34;P34;Z34;T34;W34;R35;P35;Z35;T35;W35;R36;P36;Z36;T36;W36;R37;P37;Z37;T37;W37;R38;P38;Z38;T38;W38;R39;P39;Z39;T39;W39;R40;P40;Z40;T40;W40;R41;P41;Z41;T41;W41;R41;P41;Z41;T41;W41;C41;P41;Z41;T41;W41');
        Observer.Expect('colColP', 'v41');
        Observer.Expect('prev', 'Yes');
        Observer.Expect('prevShown', '40');
        Observer.Expect('prevLog', '11:R40;R40;P40;Z40;T40;W40;C40;P40;Z40;T40;W40');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure ColsLastOk(var P: TestPage "LOF Vis Cols")
    begin
        Observer.Observe('open', Log.Take());
        Observer.Observe('last', Format(P.Last()));
        Observer.Observe('lastShown', P.Id.Value());
        Observer.Observe('lastLog', Log.Take());
        Observer.Observe('colColP', P.ColP.Value());
        Observer.Observe('prev', Format(P.Previous()));
        Observer.Observe('prevShown', P.Id.Value());
        Observer.Observe('prevLog', Log.Take());
        P.OK().Invoke();
    end;

    [Test]
    procedure Only_OpenView_21Rows_Last()
    var
        P: TestPage "LOF Vis Only";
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
        P.Close();
        Observer.Expect('open', '23:R1;R2;R3;R4;R5;R6;R7;R8;R9;R10;R11;R12;R13;R14;R15;R16;R17;R18;R19;R20;R1;R1;C1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('lastShown', '21');
        Observer.Expect('lastLog', '4:R20;R21;R21;C21');
        Observer.Expect('prev', 'Yes');
        Observer.Expect('prevShown', '20');
        Observer.Expect('prevLog', '3:R20;R20;C20');
        Observer.Verify();
    end;

    [Test]
    procedure Only_OpenView_41Rows_Last()
    var
        P: TestPage "LOF Vis Only";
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
        P.Close();
        Observer.Expect('open', '23:R1;R2;R3;R4;R5;R6;R7;R8;R9;R10;R11;R12;R13;R14;R15;R16;R17;R18;R19;R20;R1;R1;C1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('lastShown', '41');
        Observer.Expect('lastLog', '24:R20;R21;R22;R23;R24;R25;R26;R27;R28;R29;R30;R31;R32;R33;R34;R35;R36;R37;R38;R39;R40;R41;R41;C41');
        Observer.Expect('prev', 'Yes');
        Observer.Expect('prevShown', '40');
        Observer.Expect('prevLog', '3:R40;R40;C40');
        Observer.Verify();
    end;

    [Test]
    procedure Ext_OpenView_21Rows_Last()
    var
        P: TestPage "LOF Vis ExtBase";
    begin
        Initialize(21);
        P.OpenView();
        Observer.Observe('open', Log.Take());
        Observer.Observe('last', Format(P.Last()));
        Observer.Observe('lastShown', P.Id.Value());
        Observer.Observe('lastLog', Log.Take());
        Observer.Observe('colColXP', P.ColXP.Value());
        Observer.Observe('prev', Format(P.Previous()));
        Observer.Observe('prevShown', P.Id.Value());
        Observer.Observe('prevLog', Log.Take());
        P.Close();
        Observer.Expect('open', '89:R1;XP1;XT1;XZ1;R2;XP2;XT2;XZ2;R3;XP3;XT3;XZ3;R4;XP4;XT4;XZ4;R5;XP5;XT5;XZ5;R6;XP6;XT6;XZ6;R7;XP7;XT7;XZ7;R8;XP8;XT8;XZ8;R9;XP9;XT9;XZ9;R10;XP10;XT10;XZ10;R11;XP11;XT11;XZ11;R12;XP12;XT12;XZ12;R13;XP13;XT13;XZ13;R14;XP14;XT14;XZ14;R15;XP15;XT15;XZ15;R16;XP16;XT16;XZ16;R17;XP17;XT17;XZ17;R18;XP18;XT18;XZ18;R19;XP19;XT19;XZ19;R20;XP20;XT20;XZ20;R1;R1;XP1;XT1;XZ1;C1;XP1;XT1;XZ1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('lastShown', '21');
        Observer.Expect('lastLog', '13:R20;R21;XP21;XT21;XZ21;R21;XP21;XT21;XZ21;C21;XP21;XT21;XZ21');
        Observer.Expect('colColXP', 'x');
        Observer.Expect('prev', 'Yes');
        Observer.Expect('prevShown', '20');
        Observer.Expect('prevLog', '9:R20;R20;XP20;XT20;XZ20;C20;XP20;XT20;XZ20');
        Observer.Verify();
    end;

    [Test]
    procedure Ext_OpenView_41Rows_Last()
    var
        P: TestPage "LOF Vis ExtBase";
    begin
        Initialize(41);
        P.OpenView();
        Observer.Observe('open', Log.Take());
        Observer.Observe('last', Format(P.Last()));
        Observer.Observe('lastShown', P.Id.Value());
        Observer.Observe('lastLog', Log.Take());
        Observer.Observe('colColXP', P.ColXP.Value());
        Observer.Observe('prev', Format(P.Previous()));
        Observer.Observe('prevShown', P.Id.Value());
        Observer.Observe('prevLog', Log.Take());
        P.Close();
        Observer.Expect('open', '89:R1;XP1;XT1;XZ1;R2;XP2;XT2;XZ2;R3;XP3;XT3;XZ3;R4;XP4;XT4;XZ4;R5;XP5;XT5;XZ5;R6;XP6;XT6;XZ6;R7;XP7;XT7;XZ7;R8;XP8;XT8;XZ8;R9;XP9;XT9;XZ9;R10;XP10;XT10;XZ10;R11;XP11;XT11;XZ11;R12;XP12;XT12;XZ12;R13;XP13;XT13;XZ13;R14;XP14;XT14;XZ14;R15;XP15;XT15;XZ15;R16;XP16;XT16;XZ16;R17;XP17;XT17;XZ17;R18;XP18;XT18;XZ18;R19;XP19;XT19;XZ19;R20;XP20;XT20;XZ20;R1;R1;XP1;XT1;XZ1;C1;XP1;XT1;XZ1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('lastShown', '41');
        Observer.Expect('lastLog', '93:R20;R21;XP21;XT21;XZ21;R22;XP22;XT22;XZ22;R23;XP23;XT23;XZ23;R24;XP24;XT24;XZ24;R25;XP25;XT25;XZ25;R26;XP26;XT26;XZ26;R27;XP27;XT27;XZ27;R28;XP28;XT28;XZ28;R29;XP29;XT29;XZ29;R30;XP30;XT30;XZ30;R31;XP31;XT31;XZ31;R32;XP32;XT32;XZ32;R33;XP33;XT33;XZ33;R34;XP34;XT34;XZ34;R35;XP35;XT35;XZ35;R36;XP36;XT36;XZ36;R37;XP37;XT37;XZ37;R38;XP38;XT38;XZ38;R39;XP39;XT39;XZ39;R40;XP40;XT40;XZ40;R41;XP41;XT41;XZ41;R41;XP41;XT41;XZ41;C41;XP41;XT41;XZ41');
        Observer.Expect('colColXP', 'x');
        Observer.Expect('prev', 'Yes');
        Observer.Expect('prevShown', '40');
        Observer.Expect('prevLog', '9:R40;R40;XP40;XT40;XZ40;C40;XP40;XT40;XZ40');
        Observer.Verify();
    end;
    [TryFunction]
    local procedure ReadColP(var P: TestPage "LOF Vis Cols"; var Result: Text)
    begin
        Result := Format(P.ColP.Visible());
    end;

    [TryFunction]
    local procedure ReadColH(var P: TestPage "LOF Vis Cols"; var Result: Text)
    begin
        Result := Format(P.ColH.Visible());
    end;

    [TryFunction]
    local procedure ReadColZ(var P: TestPage "LOF Vis Cols"; var Result: Text)
    begin
        Result := Format(P.ColZ.Visible());
    end;

    [TryFunction]
    local procedure ReadColT(var P: TestPage "LOF Vis Cols"; var Result: Text)
    begin
        Result := Format(P.ColT.Visible());
    end;

    [TryFunction]
    local procedure ReadColW(var P: TestPage "LOF Vis Cols"; var Result: Text)
    begin
        Result := Format(P.ColW.Visible());
    end;

    [TryFunction]
    local procedure ReadColXH(var P: TestPage "LOF Vis ExtBase"; var Result: Text)
    begin
        Result := Format(P.ColXH.Visible());
    end;

    [TryFunction]
    local procedure ReadColXZ(var P: TestPage "LOF Vis ExtBase"; var Result: Text)
    begin
        Result := Format(P.ColXZ.Visible());
    end;

    [TryFunction]
    local procedure ReadColXT(var P: TestPage "LOF Vis ExtBase"; var Result: Text)
    begin
        Result := Format(P.ColXT.Visible());
    end;

    [TryFunction]
    local procedure ReadColXP(var P: TestPage "LOF Vis ExtBase"; var Result: Text)
    begin
        Result := Format(P.ColXP.Visible());
    end;

    [Test]
    procedure VisibleRead_Cols_OpenView()
    var
        P: TestPage "LOF Vis Cols";
        Seen: Text;
    begin
        Initialize(3);
        P.OpenView();
        Observer.Observe('ColP1', Format(ReadColP(P, Seen)) + '/' + Seen);
        if Seen = '' then
            Observer.ObserveError('ColP1');
        Seen := '';
        Observer.Observe('ColH1', Format(ReadColH(P, Seen)) + '/' + Seen);
        if Seen = '' then
            Observer.ObserveError('ColH1');
        Seen := '';
        Observer.Observe('ColZ1', Format(ReadColZ(P, Seen)) + '/' + Seen);
        if Seen = '' then
            Observer.ObserveError('ColZ1');
        Seen := '';
        Observer.Observe('ColT1', Format(ReadColT(P, Seen)) + '/' + Seen);
        if Seen = '' then
            Observer.ObserveError('ColT1');
        Seen := '';
        Observer.Observe('ColW1', Format(ReadColW(P, Seen)) + '/' + Seen);
        if Seen = '' then
            Observer.ObserveError('ColW1');
        Seen := '';
        P.Next();
        Observer.Observe('ColP2', Format(ReadColP(P, Seen)) + '/' + Seen);
        if Seen = '' then
            Observer.ObserveError('ColP2');
        Seen := '';
        Observer.Observe('ColH2', Format(ReadColH(P, Seen)) + '/' + Seen);
        if Seen = '' then
            Observer.ObserveError('ColH2');
        Seen := '';
        Observer.Observe('ColZ2', Format(ReadColZ(P, Seen)) + '/' + Seen);
        if Seen = '' then
            Observer.ObserveError('ColZ2');
        Seen := '';
        Observer.Observe('ColT2', Format(ReadColT(P, Seen)) + '/' + Seen);
        if Seen = '' then
            Observer.ObserveError('ColT2');
        Seen := '';
        Observer.Observe('ColW2', Format(ReadColW(P, Seen)) + '/' + Seen);
        if Seen = '' then
            Observer.ObserveError('ColW2');
        Seen := '';
        P.Close();
        Observer.Expect('ColP1', 'Yes/Yes');
        Observer.Expect('ColH1', 'No/');
        Observer.Expect('ColH1|text', 'The field with ID = n is not found on the page.');
        Observer.Expect('ColH1|code', 'TestFieldNotFound');
        Observer.Expect('ColZ1', 'Yes/No');
        Observer.Expect('ColT1', 'Yes/Yes');
        Observer.Expect('ColW1', 'Yes/No');
        Observer.Expect('ColP2', 'Yes/Yes');
        Observer.Expect('ColH2', 'No/');
        Observer.Expect('ColH2|text', 'The field with ID = n is not found on the page.');
        Observer.Expect('ColH2|code', 'TestFieldNotFound');
        Observer.Expect('ColZ2', 'Yes/No');
        Observer.Expect('ColT2', 'Yes/Yes');
        Observer.Expect('ColW2', 'Yes/No');
        Observer.Verify();
    end;

    [Test]
    procedure VisibleRead_Ext_OpenView()
    var
        P: TestPage "LOF Vis ExtBase";
        Seen: Text;
    begin
        Initialize(3);
        P.OpenView();
        Observer.Observe('ColXH1', Format(ReadColXH(P, Seen)) + '/' + Seen);
        if Seen = '' then
            Observer.ObserveError('ColXH1');
        Seen := '';
        Observer.Observe('ColXZ1', Format(ReadColXZ(P, Seen)) + '/' + Seen);
        if Seen = '' then
            Observer.ObserveError('ColXZ1');
        Seen := '';
        Observer.Observe('ColXT1', Format(ReadColXT(P, Seen)) + '/' + Seen);
        if Seen = '' then
            Observer.ObserveError('ColXT1');
        Seen := '';
        Observer.Observe('ColXP1', Format(ReadColXP(P, Seen)) + '/' + Seen);
        if Seen = '' then
            Observer.ObserveError('ColXP1');
        Seen := '';
        P.Close();
        Observer.Expect('ColXH1', 'No/');
        Observer.Expect('ColXH1|text', 'The field with ID = n is not found on the page.');
        Observer.Expect('ColXH1|code', 'TestFieldNotFound');
        Observer.Expect('ColXZ1', 'Yes/No');
        Observer.Expect('ColXT1', 'Yes/Yes');
        Observer.Expect('ColXP1', 'Yes/Yes');
        Observer.Verify();
    end;
}
