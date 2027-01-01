// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testpage/testpage-last-method
// Scope: in-scope (Cloud). TestPage.
// local object: OnAfterGetRecord that changes Rec and find triggers that skip rows, stop early or serve from a buffer, with a function column (ids 85560-85565)
// Fixtures used: Probe Observer (codeunit 69160); own objects as listed
// Probe (al-runtime-rs issue 6924 / PR 10984 review round 1): Last() after OpenView / OpenEdit / lookup variable. Log: R OnAfterGetRecord, C OnAfterGetCurrRecord, F/X function column, E extension row trigger, F(..)/N(..) find triggers.
// Result (27.5, 28.5 and 29.0, identical): see the Expect lines. A page that serves 20 or fewer rows (Skip2 and Buffer2 20 rows, Skip3 and Buffer3 13 rows, Stop15 15 rows; Skip = OnFindRecord and OnNextRecord pass over the rows whose Id is not a multiple of 2 or 3, Buffer = rows served from a temporary buffer holding only those multiples; Skip and Buffer give the same expected values) shows no walk in Last() although the table has 41 rows; Rec changed in OnAfterGetRecord is seen by the column function and OnAfterGetCurrRecord.
// CLAIM: A page that serves 20 or fewer rows (Skip2, Skip3, Buffer2, Buffer3, Stop15) shows no walk in Last() although the table has 41 rows; Rec changed in OnAfterGetRecord is seen by the column function and OnAfterGetCurrRecord.
// BC versions: 27, 28, 29

codeunit 85560 "LOF Trg Log"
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

page 85561 "LOF Trg Change"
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
        Log: Codeunit "LOF Trg Log";

    trigger OnAfterGetRecord()
    begin
        Log.Add('R' + Format(Rec.Id) + '.' + Rec.Name);
        Rec.Name += 'x';
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('C' + Format(Rec.Id) + '.' + Rec.Name);
    end;

    local procedure Calc(): Text
    begin
        Log.Add('F' + Format(Rec.Id) + '.' + Rec.Name);
        exit('v' + Rec.Name);
    end;
}

page 85562 "LOF Trg Skip"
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
        Log: Codeunit "LOF Trg Log";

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
        Dir: Integer;
    begin
        Found := Rec.Find(Which);
        if Found and (Rec.Id mod Log.GetCfg() <> 0) then begin
            if Which = '=' then
                Found := false
            else begin
                Dir := 1;
                if (Which = '+') or (Which = '<') then
                    Dir := -1;
                repeat
                    if Rec.Next(Dir) = 0 then
                        Found := false;
                until (not Found) or (Rec.Id mod Log.GetCfg() = 0);
            end;
        end;
        Log.Add('F(' + Which + ')=' + Format(Found));
        exit(Found);
    end;

    trigger OnNextRecord(Steps: Integer): Integer
    var
        Saved: Record "LOF Row";
        Moved: Integer;
        Dir: Integer;
        Remaining: Integer;
        Ok: Boolean;
    begin
        Dir := 1;
        if Steps < 0 then
            Dir := -1;
        Remaining := Abs(Steps);
        Ok := true;
        while Ok and (Remaining > 0) do begin
            Saved := Rec;
            repeat
                if Rec.Next(Dir) = 0 then
                    Ok := false;
            until (not Ok) or (Rec.Id mod Log.GetCfg() = 0);
            if Ok then begin
                Moved += Dir;
                Remaining -= 1;
            end else
                Rec := Saved;
        end;
        Log.Add('N(' + Format(Steps) + ')=' + Format(Moved));
        exit(Moved);
    end;

    local procedure Calc(): Text
    begin
        Log.Add('F' + Format(Rec.Id));
        exit('v' + Format(Rec.Id));
    end;
}

page 85563 "LOF Trg Stop"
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
        Log: Codeunit "LOF Trg Log";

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
        if (Steps > 0) and (Rec.Id >= Log.GetCfg()) then
            Moved := 0
        else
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

page 85564 "LOF Trg Buffer"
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
        Log: Codeunit "LOF Trg Log";
        Buf: Record "LOF Row" temporary;
        Loaded: Boolean;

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
        Load();
        Buf := Rec;
        Found := Buf.Find(Which);
        if Found then
            Rec := Buf;
        Log.Add('F(' + Which + ')=' + Format(Found));
        exit(Found);
    end;

    trigger OnNextRecord(Steps: Integer): Integer
    var
        Moved: Integer;
    begin
        Load();
        Buf := Rec;
        Moved := Buf.Next(Steps);
        if Moved <> 0 then
            Rec := Buf;
        Log.Add('N(' + Format(Steps) + ')=' + Format(Moved));
        exit(Moved);
    end;

    local procedure Load()
    var
        Source: Record "LOF Row";
    begin
        if Loaded then
            exit;
        Loaded := true;
        if Source.FindSet() then
            repeat
                if Source.Id mod Log.GetCfg() = 0 then begin
                    Buf := Source;
                    Buf.Insert();
                end;
            until Source.Next() = 0;
    end;

    local procedure Calc(): Text
    begin
        Log.Add('F' + Format(Rec.Id));
        exit('v' + Format(Rec.Id));
    end;
}

codeunit 85565 "LOF Trg Tests"
{
    Subtype = Test;
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LOF Trg Log";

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
    procedure Change_OpenView_41Rows_Last()
    var
        P: TestPage "LOF Trg Change";
    begin
        Initialize(41);
        P.OpenView();
        Observer.Observe('open', Log.Take());
        Observer.Observe('last', Format(P.Last()));
        Observer.Observe('lastShown', P.Id.Value());
        Observer.Observe('lastLog', Log.Take());
        Observer.Observe('colCalcCol', P.CalcCol.Value());
        Observer.Observe('colName', P.Name.Value());
        Observer.Observe('prev', Format(P.Previous()));
        Observer.Observe('prevShown', P.Id.Value());
        Observer.Observe('prevLog', Log.Take());
        P.Close();
        Observer.Expect('open', '45:R1.N1;F1.N1x;R2.N2;F2.N2x;R3.N3;F3.N3x;R4.N4;F4.N4x;R5.N5;F5.N5x;R6.N6;F6.N6x;R7.N7;F7.N7x;R8.N8;F8.N8x;R9.N9;F9.N9x;R10.N10;F10.N10x;R11.N11;F11.N11x;R12.N12;F12.N12x;R13.N13;F13.N13x;R14.N14;F14.N14x;R15.N15;F15.N15x;R16.N16;F16.N16x;R17.N17;F17.N17x;R18.N18;F18.N18x;R19.N19;F19.N19x;R20.N20;F20.N20x;R1.N1;R1.N1;F1.N1x;C1.N1x;F1.N1x');
        Observer.Expect('last', 'Yes');
        Observer.Expect('lastShown', '41');
        Observer.Expect('lastLog', '47:R20.N20;R21.N21;F21.N21x;R22.N22;F22.N22x;R23.N23;F23.N23x;R24.N24;F24.N24x;R25.N25;F25.N25x;R26.N26;F26.N26x;R27.N27;F27.N27x;R28.N28;F28.N28x;R29.N29;F29.N29x;R30.N30;F30.N30x;R31.N31;F31.N31x;R32.N32;F32.N32x;R33.N33;F33.N33x;R34.N34;F34.N34x;R35.N35;F35.N35x;R36.N36;F36.N36x;R37.N37;F37.N37x;R38.N38;F38.N38x;R39.N39;F39.N39x;R40.N40;F40.N40x;R41.N41;F41.N41x;R41.N41;F41.N41x;C41.N41x;F41.N41x');
        Observer.Expect('colCalcCol', 'vN41x');
        Observer.Expect('colName', 'N41x');
        Observer.Expect('prev', 'Yes');
        Observer.Expect('prevShown', '40');
        Observer.Expect('prevLog', '5:R40.N40;R40.N40;F40.N40x;C40.N40x;F40.N40x');
        Observer.Verify();
    end;

    [Test]
    procedure Change_OpenView_25Rows_Last()
    var
        P: TestPage "LOF Trg Change";
    begin
        Initialize(25);
        P.OpenView();
        Observer.Observe('open', Log.Take());
        Observer.Observe('last', Format(P.Last()));
        Observer.Observe('lastShown', P.Id.Value());
        Observer.Observe('lastLog', Log.Take());
        Observer.Observe('colCalcCol', P.CalcCol.Value());
        Observer.Observe('colName', P.Name.Value());
        Observer.Observe('prev', Format(P.Previous()));
        Observer.Observe('prevShown', P.Id.Value());
        Observer.Observe('prevLog', Log.Take());
        P.Close();
        Observer.Expect('open', '45:R1.N1;F1.N1x;R2.N2;F2.N2x;R3.N3;F3.N3x;R4.N4;F4.N4x;R5.N5;F5.N5x;R6.N6;F6.N6x;R7.N7;F7.N7x;R8.N8;F8.N8x;R9.N9;F9.N9x;R10.N10;F10.N10x;R11.N11;F11.N11x;R12.N12;F12.N12x;R13.N13;F13.N13x;R14.N14;F14.N14x;R15.N15;F15.N15x;R16.N16;F16.N16x;R17.N17;F17.N17x;R18.N18;F18.N18x;R19.N19;F19.N19x;R20.N20;F20.N20x;R1.N1;R1.N1;F1.N1x;C1.N1x;F1.N1x');
        Observer.Expect('last', 'Yes');
        Observer.Expect('lastShown', '25');
        Observer.Expect('lastLog', '15:R20.N20;R21.N21;F21.N21x;R22.N22;F22.N22x;R23.N23;F23.N23x;R24.N24;F24.N24x;R25.N25;F25.N25x;R25.N25;F25.N25x;C25.N25x;F25.N25x');
        Observer.Expect('colCalcCol', 'vN25x');
        Observer.Expect('colName', 'N25x');
        Observer.Expect('prev', 'Yes');
        Observer.Expect('prevShown', '24');
        Observer.Expect('prevLog', '5:R24.N24;R24.N24;F24.N24x;C24.N24x;F24.N24x');
        Observer.Verify();
    end;

    [Test]
    procedure Change_OpenView_20Rows_Last()
    var
        P: TestPage "LOF Trg Change";
    begin
        Initialize(20);
        P.OpenView();
        Observer.Observe('open', Log.Take());
        Observer.Observe('last', Format(P.Last()));
        Observer.Observe('lastShown', P.Id.Value());
        Observer.Observe('lastLog', Log.Take());
        Observer.Observe('colCalcCol', P.CalcCol.Value());
        Observer.Observe('colName', P.Name.Value());
        Observer.Observe('prev', Format(P.Previous()));
        Observer.Observe('prevShown', P.Id.Value());
        Observer.Observe('prevLog', Log.Take());
        P.Close();
        Observer.Expect('open', '45:R1.N1;F1.N1x;R2.N2;F2.N2x;R3.N3;F3.N3x;R4.N4;F4.N4x;R5.N5;F5.N5x;R6.N6;F6.N6x;R7.N7;F7.N7x;R8.N8;F8.N8x;R9.N9;F9.N9x;R10.N10;F10.N10x;R11.N11;F11.N11x;R12.N12;F12.N12x;R13.N13;F13.N13x;R14.N14;F14.N14x;R15.N15;F15.N15x;R16.N16;F16.N16x;R17.N17;F17.N17x;R18.N18;F18.N18x;R19.N19;F19.N19x;R20.N20;F20.N20x;R1.N1;R1.N1;F1.N1x;C1.N1x;F1.N1x');
        Observer.Expect('last', 'Yes');
        Observer.Expect('lastShown', '20');
        Observer.Expect('lastLog', '5:R20.N20;R20.N20;F20.N20x;C20.N20x;F20.N20x');
        Observer.Expect('colCalcCol', 'vN20x');
        Observer.Expect('colName', 'N20x');
        Observer.Expect('prev', 'Yes');
        Observer.Expect('prevShown', '19');
        Observer.Expect('prevLog', '5:R19.N19;R19.N19;F19.N19x;C19.N19x;F19.N19x');
        Observer.Verify();
    end;

    [Test]
    procedure Skip2_OpenView_41Rows_Last()
    var
        P: TestPage "LOF Trg Skip";
    begin
        Initialize(41);
        Log.SetCfg(2);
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
        Observer.Expect('open', '67:F(=><)=Yes;R2;F2;N(1)=1;R4;F4;N(1)=1;R6;F6;N(1)=1;R8;F8;N(1)=1;R10;F10;N(1)=1;R12;F12;N(1)=1;R14;F14;N(1)=1;R16;F16;N(1)=1;R18;F18;N(1)=1;R20;F20;N(1)=1;R22;F22;N(1)=1;R24;F24;N(1)=1;R26;F26;N(1)=1;R28;F28;N(1)=1;R30;F30;N(1)=1;R32;F32;N(1)=1;R34;F34;N(1)=1;R36;F36;N(1)=1;R38;F38;N(1)=1;R40;F40;R2;N(-1)=0;F(=)=Yes;R2;F2;C2;F2');
        Observer.Expect('last', 'Yes');
        Observer.Expect('lastShown', '40');
        Observer.Expect('lastLog', '8:R40;N(1)=0;R40;F(=)=Yes;R40;F40;C40;F40');
        Observer.Expect('colCalcCol', 'v40');
        Observer.Expect('prev', 'Yes');
        Observer.Expect('prevShown', '38');
        Observer.Expect('prevLog', '6:R38;F(=)=Yes;R38;F38;C38;F38');
        Observer.Verify();
    end;

    [Test]
    procedure Skip3_OpenView_41Rows_Last()
    var
        P: TestPage "LOF Trg Skip";
    begin
        Initialize(41);
        Log.SetCfg(3);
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
        Observer.Expect('open', '47:F(=><)=Yes;R3;F3;N(1)=1;R6;F6;N(1)=1;R9;F9;N(1)=1;R12;F12;N(1)=1;R15;F15;N(1)=1;R18;F18;N(1)=1;R21;F21;N(1)=1;R24;F24;N(1)=1;R27;F27;N(1)=1;R30;F30;N(1)=1;R33;F33;N(1)=1;R36;F36;N(1)=1;R39;F39;N(1)=0;R3;N(-1)=0;F(=)=Yes;R3;F3;C3;F3');
        Observer.Expect('last', 'Yes');
        Observer.Expect('lastShown', '39');
        Observer.Expect('lastLog', '6:R39;F(=)=Yes;R39;F39;C39;F39');
        Observer.Expect('colCalcCol', 'v39');
        Observer.Expect('prev', 'Yes');
        Observer.Expect('prevShown', '36');
        Observer.Expect('prevLog', '6:R36;F(=)=Yes;R36;F36;C36;F36');
        Observer.Verify();
    end;

    [Test]
    procedure Stop25_OpenView_41Rows_Last()
    var
        P: TestPage "LOF Trg Stop";
    begin
        Initialize(41);
        Log.SetCfg(25);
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
        Observer.Expect('lastShown', '25');
        Observer.Expect('lastLog', '22:R20;N(1)=1;R21;F21;N(1)=1;R22;F22;N(1)=1;R23;F23;N(1)=1;R24;F24;N(1)=1;R25;F25;N(1)=0;F(=)=Yes;R25;F25;C25;F25');
        Observer.Expect('colCalcCol', 'v25');
        Observer.Expect('prev', 'Yes');
        Observer.Expect('prevShown', '24');
        Observer.Expect('prevLog', '6:R24;F(=)=Yes;R24;F24;C24;F24');
        Observer.Verify();
    end;

    [Test]
    procedure Stop15_OpenView_41Rows_Last()
    var
        P: TestPage "LOF Trg Stop";
    begin
        Initialize(41);
        Log.SetCfg(15);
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
        Observer.Expect('open', '53:F(=><)=Yes;R1;F1;N(1)=1;R2;F2;N(1)=1;R3;F3;N(1)=1;R4;F4;N(1)=1;R5;F5;N(1)=1;R6;F6;N(1)=1;R7;F7;N(1)=1;R8;F8;N(1)=1;R9;F9;N(1)=1;R10;F10;N(1)=1;R11;F11;N(1)=1;R12;F12;N(1)=1;R13;F13;N(1)=1;R14;F14;N(1)=1;R15;F15;N(1)=0;R1;N(-1)=0;F(=)=Yes;R1;F1;C1;F1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('lastShown', '15');
        Observer.Expect('lastLog', '6:R15;F(=)=Yes;R15;F15;C15;F15');
        Observer.Expect('colCalcCol', 'v15');
        Observer.Expect('prev', 'Yes');
        Observer.Expect('prevShown', '14');
        Observer.Expect('prevLog', '6:R14;F(=)=Yes;R14;F14;C14;F14');
        Observer.Verify();
    end;

    [Test]
    procedure Buffer2_OpenView_41Rows_Last()
    var
        P: TestPage "LOF Trg Buffer";
    begin
        Initialize(41);
        Log.SetCfg(2);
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
        Observer.Expect('open', '67:F(=><)=Yes;R2;F2;N(1)=1;R4;F4;N(1)=1;R6;F6;N(1)=1;R8;F8;N(1)=1;R10;F10;N(1)=1;R12;F12;N(1)=1;R14;F14;N(1)=1;R16;F16;N(1)=1;R18;F18;N(1)=1;R20;F20;N(1)=1;R22;F22;N(1)=1;R24;F24;N(1)=1;R26;F26;N(1)=1;R28;F28;N(1)=1;R30;F30;N(1)=1;R32;F32;N(1)=1;R34;F34;N(1)=1;R36;F36;N(1)=1;R38;F38;N(1)=1;R40;F40;R2;N(-1)=0;F(=)=Yes;R2;F2;C2;F2');
        Observer.Expect('last', 'Yes');
        Observer.Expect('lastShown', '40');
        Observer.Expect('lastLog', '8:R40;N(1)=0;R40;F(=)=Yes;R40;F40;C40;F40');
        Observer.Expect('colCalcCol', 'v40');
        Observer.Expect('prev', 'Yes');
        Observer.Expect('prevShown', '38');
        Observer.Expect('prevLog', '6:R38;F(=)=Yes;R38;F38;C38;F38');
        Observer.Verify();
    end;

    [Test]
    procedure Buffer3_OpenView_41Rows_Last()
    var
        P: TestPage "LOF Trg Buffer";
    begin
        Initialize(41);
        Log.SetCfg(3);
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
        Observer.Expect('open', '47:F(=><)=Yes;R3;F3;N(1)=1;R6;F6;N(1)=1;R9;F9;N(1)=1;R12;F12;N(1)=1;R15;F15;N(1)=1;R18;F18;N(1)=1;R21;F21;N(1)=1;R24;F24;N(1)=1;R27;F27;N(1)=1;R30;F30;N(1)=1;R33;F33;N(1)=1;R36;F36;N(1)=1;R39;F39;N(1)=0;R3;N(-1)=0;F(=)=Yes;R3;F3;C3;F3');
        Observer.Expect('last', 'Yes');
        Observer.Expect('lastShown', '39');
        Observer.Expect('lastLog', '6:R39;F(=)=Yes;R39;F39;C39;F39');
        Observer.Expect('colCalcCol', 'v39');
        Observer.Expect('prev', 'Yes');
        Observer.Expect('prevShown', '36');
        Observer.Expect('prevLog', '6:R36;F(=)=Yes;R36;F36;C36;F36');
        Observer.Verify();
    end;
}
