// BC Documentation: https://learn.microsoft.com/dynamics365/business-central/dev-itpro/developer/triggers-auto/pagefield/devenv-onvalidate-pagefield-trigger
// Scope: which TestPage SetValue runs the OnValidate chain a second time, when a trigger writes the value the control
// held before SetValue.
// Fixtures used: one page per page kind, each with the variable and field controls that its tests use.
page 60803 "OVR Card"
{
    PageType = Card;
    SourceTable = "OVR Row";
    ApplicationArea = All;
    layout
    {
        area(Content)
        {
            group(G)
            {
                field(VInt; GInt)
                {
                    ApplicationArea = All;
                    trigger OnValidate()
                    var
                        Wr: Integer;
                    begin
                        Ctl.Log('c:Int=' + Format(GInt, 0, 9));
                        Wr := Ctl.Pick('c');
                        if Wr = -1 then
                            Error('second');
                        if (Wr > 0) and (Wr < 90) or (Wr > 100) then
                            GInt := Ctl.VInt(Wr);
                        if Ctl.Restore(Wr) then
                            GInt := Ctl.VInt(1);
                        if Wr = 90 then
                            G2 := 55;
                    end;
                }
                field(FBool; Rec.FBool)
                {
                    ApplicationArea = All;
                    trigger OnValidate()
                    var
                        Wr: Integer;
                    begin
                        Ctl.Log('c:Bool=' + Format(Rec.FBool, 0, 9) + '(x' + Format(xRec.FBool, 0, 9) + ')');
                        Wr := Ctl.Pick('c');
                        if Wr = -1 then
                            Error('second');
                        if (Wr > 0) and (Wr < 90) or (Wr > 100) then
                            Rec.FBool := Ctl.VBool(Wr);
                        if Ctl.Restore(Wr) then
                            Rec.FBool := Ctl.VBool(1);
                        if Wr = 90 then
                            G2 := 55;
                        if Wr = 91 then
                            Rec.Validate(FBool);
                        if Wr = 92 then
                            Rec.Validate(FBool, Ctl.VBool(2));
                    end;
                }
                field(FInt; Rec.FInt)
                {
                    ApplicationArea = All;
                    trigger OnValidate()
                    var
                        Wr: Integer;
                    begin
                        Ctl.Log('c:Int=' + Format(Rec.FInt, 0, 9) + '(x' + Format(xRec.FInt, 0, 9) + ')');
                        Wr := Ctl.Pick('c');
                        if Wr = -1 then
                            Error('second');
                        if (Wr > 0) and (Wr < 90) or (Wr > 100) then
                            Rec.FInt := Ctl.VInt(Wr);
                        if Ctl.Restore(Wr) then
                            Rec.FInt := Ctl.VInt(1);
                        if Wr = 90 then
                            G2 := 55;
                        if Wr = 91 then
                            Rec.Validate(FInt);
                        if Wr = 92 then
                            Rec.Validate(FInt, Ctl.VInt(2));
                    end;
                }
                field(FDec; Rec.FDec)
                {
                    ApplicationArea = All;
                    trigger OnValidate()
                    var
                        Wr: Integer;
                    begin
                        Ctl.Log('c:Dec=' + Format(Rec.FDec, 0, 9) + '(x' + Format(xRec.FDec, 0, 9) + ')');
                        Wr := Ctl.Pick('c');
                        if Wr = -1 then
                            Error('second');
                        if (Wr > 0) and (Wr < 90) or (Wr > 100) then
                            Rec.FDec := Ctl.VDec(Wr);
                        if Ctl.Restore(Wr) then
                            Rec.FDec := Ctl.VDec(1);
                        if Wr = 90 then
                            G2 := 55;
                        if Wr = 91 then
                            Rec.Validate(FDec);
                        if Wr = 92 then
                            Rec.Validate(FDec, Ctl.VDec(2));
                    end;
                }
                field(FCode; Rec.FCode)
                {
                    ApplicationArea = All;
                    trigger OnValidate()
                    var
                        Wr: Integer;
                    begin
                        Ctl.Log('c:Code=' + Format(Rec.FCode, 0, 9) + '(x' + Format(xRec.FCode, 0, 9) + ')');
                        Wr := Ctl.Pick('c');
                        if Wr = -1 then
                            Error('second');
                        if (Wr > 0) and (Wr < 90) or (Wr > 100) then
                            Rec.FCode := Ctl.VCode(Wr);
                        if Ctl.Restore(Wr) then
                            Rec.FCode := Ctl.VCode(1);
                        if Wr = 90 then
                            G2 := 55;
                        if Wr = 91 then
                            Rec.Validate(FCode);
                        if Wr = 92 then
                            Rec.Validate(FCode, Ctl.VCode(2));
                    end;
                }
                field(FText; Rec.FText)
                {
                    ApplicationArea = All;
                    trigger OnValidate()
                    var
                        Wr: Integer;
                    begin
                        Ctl.Log('c:Text=' + Format(Rec.FText, 0, 9) + '(x' + Format(xRec.FText, 0, 9) + ')');
                        Wr := Ctl.Pick('c');
                        if Wr = -1 then
                            Error('second');
                        if (Wr > 0) and (Wr < 90) or (Wr > 100) then
                            Rec.FText := Ctl.VText(Wr);
                        if Ctl.Restore(Wr) then
                            Rec.FText := Ctl.VText(1);
                        if Wr = 90 then
                            G2 := 55;
                        if Wr = 91 then
                            Rec.Validate(FText);
                        if Wr = 92 then
                            Rec.Validate(FText, Ctl.VText(2));
                    end;
                }
                field(FOpt; Rec.FOpt)
                {
                    ApplicationArea = All;
                    trigger OnValidate()
                    var
                        Wr: Integer;
                    begin
                        Ctl.Log('c:Opt=' + Format(Rec.FOpt, 0, 9) + '(x' + Format(xRec.FOpt, 0, 9) + ')');
                        Wr := Ctl.Pick('c');
                        if Wr = -1 then
                            Error('second');
                        if (Wr > 0) and (Wr < 90) or (Wr > 100) then
                            Rec.FOpt := Ctl.VOpt(Wr);
                        if Ctl.Restore(Wr) then
                            Rec.FOpt := Ctl.VOpt(1);
                        if Wr = 90 then
                            G2 := 55;
                        if Wr = 91 then
                            Rec.Validate(FOpt);
                        if Wr = 92 then
                            Rec.Validate(FOpt, Ctl.VOpt(2));
                    end;
                }
                field(FEnum; Rec.FEnum)
                {
                    ApplicationArea = All;
                    trigger OnValidate()
                    var
                        Wr: Integer;
                    begin
                        Ctl.Log('c:Enum=' + Format(Rec.FEnum, 0, 9) + '(x' + Format(xRec.FEnum, 0, 9) + ')');
                        Wr := Ctl.Pick('c');
                        if Wr = -1 then
                            Error('second');
                        if (Wr > 0) and (Wr < 90) or (Wr > 100) then
                            Rec.FEnum := Ctl.VEnum(Wr);
                        if Ctl.Restore(Wr) then
                            Rec.FEnum := Ctl.VEnum(1);
                        if Wr = 90 then
                            G2 := 55;
                        if Wr = 91 then
                            Rec.Validate(FEnum);
                        if Wr = 92 then
                            Rec.Validate(FEnum, Ctl.VEnum(2));
                    end;
                }
                field(FDate; Rec.FDate)
                {
                    ApplicationArea = All;
                    trigger OnValidate()
                    var
                        Wr: Integer;
                    begin
                        Ctl.Log('c:Date=' + Format(Rec.FDate, 0, 9) + '(x' + Format(xRec.FDate, 0, 9) + ')');
                        Wr := Ctl.Pick('c');
                        if Wr = -1 then
                            Error('second');
                        if (Wr > 0) and (Wr < 90) or (Wr > 100) then
                            Rec.FDate := Ctl.VDate(Wr);
                        if Ctl.Restore(Wr) then
                            Rec.FDate := Ctl.VDate(1);
                        if Wr = 90 then
                            G2 := 55;
                        if Wr = 91 then
                            Rec.Validate(FDate);
                        if Wr = 92 then
                            Rec.Validate(FDate, Ctl.VDate(2));
                    end;
                }
                field(FL; Rec.FL)
                {
                    ApplicationArea = All;
                    trigger OnValidate()
                    var
                        Wr: Integer;
                    begin
                        Ctl.Log('c:Int=' + Format(Rec.FL, 0, 9));
                        Wr := Ctl.Pick('c');
                        if Wr = -1 then
                            Error('second');
                        if (Wr > 0) and (Wr < 90) or (Wr > 100) then
                            Rec.FL := Ctl.VInt(Wr);
                        if Ctl.Restore(Wr) then
                            Rec.FL := Ctl.VInt(1);
                        if Wr = 90 then
                            G2 := 55;
                    end;
                    trigger OnLookup(var Text: Text): Boolean
                    begin
                        Ctl.Log('lookup');
                        Text := '5';
                        exit(true);
                    end;
                    trigger OnAssistEdit()
                    begin
                        Ctl.Log('assist');
                        Rec.FL := 5;
                    end;
                    trigger OnDrillDown()
                    begin
                        Ctl.Log('drill');
                        Rec.FL := 5;
                    end;
                }
            }
        }
    }

    trigger OnOpenPage()
    begin
        if Ctl.IsPreset() then begin
            GBool := Ctl.VBool(Ctl.PresetW());
            GInt := Ctl.VInt(Ctl.PresetW());
            GDec := Ctl.VDec(Ctl.PresetW());
            GCode := Ctl.VCode(Ctl.PresetW());
            GText := Ctl.VText(Ctl.PresetW());
            GOpt := Ctl.VOpt(Ctl.PresetW());
            GEnum := Ctl.VEnum(Ctl.PresetW());
            GDate := Ctl.VDate(Ctl.PresetW());
        end;
    end;

    var
        GBool: Boolean;
        GInt: Integer;
        GDec: Decimal;
        GCode: Code[20];
        GText: Text[50];
        GOpt: Option A,B,C,D;
        GEnum: Enum "OVR Enum";
        GDate: Date;
        G2: Integer;
        GL: Integer;
        GR: Code[20];
        Ctl: Codeunit "OVR Ctl";
}

page 60804 "OVR Temp Card"
{
    PageType = Card;
    SourceTable = "OVR Row";
    SourceTableTemporary = true;
    ApplicationArea = All;
    layout
    {
        area(Content)
        {
            group(G)
            {
                field(VInt; GInt)
                {
                    ApplicationArea = All;
                    trigger OnValidate()
                    var
                        Wr: Integer;
                    begin
                        Ctl.Log('c:Int=' + Format(GInt, 0, 9));
                        Wr := Ctl.Pick('c');
                        if Wr = -1 then
                            Error('second');
                        if (Wr > 0) and (Wr < 90) or (Wr > 100) then
                            GInt := Ctl.VInt(Wr);
                        if Ctl.Restore(Wr) then
                            GInt := Ctl.VInt(1);
                        if Wr = 90 then
                            G2 := 55;
                    end;
                }
                field(FInt; Rec.FInt)
                {
                    ApplicationArea = All;
                    trigger OnValidate()
                    var
                        Wr: Integer;
                    begin
                        Ctl.Log('c:Int=' + Format(Rec.FInt, 0, 9) + '(x' + Format(xRec.FInt, 0, 9) + ')');
                        Wr := Ctl.Pick('c');
                        if Wr = -1 then
                            Error('second');
                        if (Wr > 0) and (Wr < 90) or (Wr > 100) then
                            Rec.FInt := Ctl.VInt(Wr);
                        if Ctl.Restore(Wr) then
                            Rec.FInt := Ctl.VInt(1);
                        if Wr = 90 then
                            G2 := 55;
                        if Wr = 91 then
                            Rec.Validate(FInt);
                        if Wr = 92 then
                            Rec.Validate(FInt, Ctl.VInt(2));
                    end;
                }
            }
        }
    }

    trigger OnOpenPage()
    begin
        Rec.ID := 1;
        if Ctl.IsPreset() then begin
            Rec.FBool := Ctl.VBool(Ctl.PresetW());
            Rec.FInt := Ctl.VInt(Ctl.PresetW());
            Rec.FDec := Ctl.VDec(Ctl.PresetW());
            Rec.FCode := Ctl.VCode(Ctl.PresetW());
            Rec.FText := Ctl.VText(Ctl.PresetW());
            Rec.FOpt := Ctl.VOpt(Ctl.PresetW());
            Rec.FEnum := Ctl.VEnum(Ctl.PresetW());
            Rec.FDate := Ctl.VDate(Ctl.PresetW());
        end;
        Rec.Insert();
        if Ctl.IsPreset() then begin
            GBool := Ctl.VBool(Ctl.PresetW());
            GInt := Ctl.VInt(Ctl.PresetW());
            GDec := Ctl.VDec(Ctl.PresetW());
            GCode := Ctl.VCode(Ctl.PresetW());
            GText := Ctl.VText(Ctl.PresetW());
            GOpt := Ctl.VOpt(Ctl.PresetW());
            GEnum := Ctl.VEnum(Ctl.PresetW());
            GDate := Ctl.VDate(Ctl.PresetW());
        end;
    end;

    var
        GBool: Boolean;
        GInt: Integer;
        GDec: Decimal;
        GCode: Code[20];
        GText: Text[50];
        GOpt: Option A,B,C,D;
        GEnum: Enum "OVR Enum";
        GDate: Date;
        G2: Integer;
        GL: Integer;
        GR: Code[20];
        Ctl: Codeunit "OVR Ctl";
}

page 60807 "OVR List"
{
    PageType = List;
    SourceTable = "OVR Row";
    ApplicationArea = All;
    layout
    {
        area(Content)
        {
            repeater(R)
            {
                field(VBool; GBool)
                {
                    ApplicationArea = All;
                    trigger OnValidate()
                    var
                        Wr: Integer;
                    begin
                        Ctl.Log('c:Bool=' + Format(GBool, 0, 9));
                        Wr := Ctl.Pick('c');
                        if Wr = -1 then
                            Error('second');
                        if (Wr > 0) and (Wr < 90) or (Wr > 100) then
                            GBool := Ctl.VBool(Wr);
                        if Ctl.Restore(Wr) then
                            GBool := Ctl.VBool(1);
                        if Wr = 90 then
                            G2 := 55;
                    end;
                }
                field(VInt; GInt)
                {
                    ApplicationArea = All;
                    trigger OnValidate()
                    var
                        Wr: Integer;
                    begin
                        Ctl.Log('c:Int=' + Format(GInt, 0, 9));
                        Wr := Ctl.Pick('c');
                        if Wr = -1 then
                            Error('second');
                        if (Wr > 0) and (Wr < 90) or (Wr > 100) then
                            GInt := Ctl.VInt(Wr);
                        if Ctl.Restore(Wr) then
                            GInt := Ctl.VInt(1);
                        if Wr = 90 then
                            G2 := 55;
                    end;
                }
                field(FBool; Rec.FBool)
                {
                    ApplicationArea = All;
                    trigger OnValidate()
                    var
                        Wr: Integer;
                    begin
                        Ctl.Log('c:Bool=' + Format(Rec.FBool, 0, 9) + '(x' + Format(xRec.FBool, 0, 9) + ')');
                        Wr := Ctl.Pick('c');
                        if Wr = -1 then
                            Error('second');
                        if (Wr > 0) and (Wr < 90) or (Wr > 100) then
                            Rec.FBool := Ctl.VBool(Wr);
                        if Ctl.Restore(Wr) then
                            Rec.FBool := Ctl.VBool(1);
                        if Wr = 90 then
                            G2 := 55;
                        if Wr = 91 then
                            Rec.Validate(FBool);
                        if Wr = 92 then
                            Rec.Validate(FBool, Ctl.VBool(2));
                    end;
                }
                field(FInt; Rec.FInt)
                {
                    ApplicationArea = All;
                    trigger OnValidate()
                    var
                        Wr: Integer;
                    begin
                        Ctl.Log('c:Int=' + Format(Rec.FInt, 0, 9) + '(x' + Format(xRec.FInt, 0, 9) + ')');
                        Wr := Ctl.Pick('c');
                        if Wr = -1 then
                            Error('second');
                        if (Wr > 0) and (Wr < 90) or (Wr > 100) then
                            Rec.FInt := Ctl.VInt(Wr);
                        if Ctl.Restore(Wr) then
                            Rec.FInt := Ctl.VInt(1);
                        if Wr = 90 then
                            G2 := 55;
                        if Wr = 91 then
                            Rec.Validate(FInt);
                        if Wr = 92 then
                            Rec.Validate(FInt, Ctl.VInt(2));
                    end;
                }
                field(FDec; Rec.FDec)
                {
                    ApplicationArea = All;
                    trigger OnValidate()
                    var
                        Wr: Integer;
                    begin
                        Ctl.Log('c:Dec=' + Format(Rec.FDec, 0, 9) + '(x' + Format(xRec.FDec, 0, 9) + ')');
                        Wr := Ctl.Pick('c');
                        if Wr = -1 then
                            Error('second');
                        if (Wr > 0) and (Wr < 90) or (Wr > 100) then
                            Rec.FDec := Ctl.VDec(Wr);
                        if Ctl.Restore(Wr) then
                            Rec.FDec := Ctl.VDec(1);
                        if Wr = 90 then
                            G2 := 55;
                        if Wr = 91 then
                            Rec.Validate(FDec);
                        if Wr = 92 then
                            Rec.Validate(FDec, Ctl.VDec(2));
                    end;
                }
                field(FCode; Rec.FCode)
                {
                    ApplicationArea = All;
                    trigger OnValidate()
                    var
                        Wr: Integer;
                    begin
                        Ctl.Log('c:Code=' + Format(Rec.FCode, 0, 9) + '(x' + Format(xRec.FCode, 0, 9) + ')');
                        Wr := Ctl.Pick('c');
                        if Wr = -1 then
                            Error('second');
                        if (Wr > 0) and (Wr < 90) or (Wr > 100) then
                            Rec.FCode := Ctl.VCode(Wr);
                        if Ctl.Restore(Wr) then
                            Rec.FCode := Ctl.VCode(1);
                        if Wr = 90 then
                            G2 := 55;
                        if Wr = 91 then
                            Rec.Validate(FCode);
                        if Wr = 92 then
                            Rec.Validate(FCode, Ctl.VCode(2));
                    end;
                }
                field(FText; Rec.FText)
                {
                    ApplicationArea = All;
                    trigger OnValidate()
                    var
                        Wr: Integer;
                    begin
                        Ctl.Log('c:Text=' + Format(Rec.FText, 0, 9) + '(x' + Format(xRec.FText, 0, 9) + ')');
                        Wr := Ctl.Pick('c');
                        if Wr = -1 then
                            Error('second');
                        if (Wr > 0) and (Wr < 90) or (Wr > 100) then
                            Rec.FText := Ctl.VText(Wr);
                        if Ctl.Restore(Wr) then
                            Rec.FText := Ctl.VText(1);
                        if Wr = 90 then
                            G2 := 55;
                        if Wr = 91 then
                            Rec.Validate(FText);
                        if Wr = 92 then
                            Rec.Validate(FText, Ctl.VText(2));
                    end;
                }
                field(FOpt; Rec.FOpt)
                {
                    ApplicationArea = All;
                    trigger OnValidate()
                    var
                        Wr: Integer;
                    begin
                        Ctl.Log('c:Opt=' + Format(Rec.FOpt, 0, 9) + '(x' + Format(xRec.FOpt, 0, 9) + ')');
                        Wr := Ctl.Pick('c');
                        if Wr = -1 then
                            Error('second');
                        if (Wr > 0) and (Wr < 90) or (Wr > 100) then
                            Rec.FOpt := Ctl.VOpt(Wr);
                        if Ctl.Restore(Wr) then
                            Rec.FOpt := Ctl.VOpt(1);
                        if Wr = 90 then
                            G2 := 55;
                        if Wr = 91 then
                            Rec.Validate(FOpt);
                        if Wr = 92 then
                            Rec.Validate(FOpt, Ctl.VOpt(2));
                    end;
                }
                field(FEnum; Rec.FEnum)
                {
                    ApplicationArea = All;
                    trigger OnValidate()
                    var
                        Wr: Integer;
                    begin
                        Ctl.Log('c:Enum=' + Format(Rec.FEnum, 0, 9) + '(x' + Format(xRec.FEnum, 0, 9) + ')');
                        Wr := Ctl.Pick('c');
                        if Wr = -1 then
                            Error('second');
                        if (Wr > 0) and (Wr < 90) or (Wr > 100) then
                            Rec.FEnum := Ctl.VEnum(Wr);
                        if Ctl.Restore(Wr) then
                            Rec.FEnum := Ctl.VEnum(1);
                        if Wr = 90 then
                            G2 := 55;
                        if Wr = 91 then
                            Rec.Validate(FEnum);
                        if Wr = 92 then
                            Rec.Validate(FEnum, Ctl.VEnum(2));
                    end;
                }
                field(FDate; Rec.FDate)
                {
                    ApplicationArea = All;
                    trigger OnValidate()
                    var
                        Wr: Integer;
                    begin
                        Ctl.Log('c:Date=' + Format(Rec.FDate, 0, 9) + '(x' + Format(xRec.FDate, 0, 9) + ')');
                        Wr := Ctl.Pick('c');
                        if Wr = -1 then
                            Error('second');
                        if (Wr > 0) and (Wr < 90) or (Wr > 100) then
                            Rec.FDate := Ctl.VDate(Wr);
                        if Ctl.Restore(Wr) then
                            Rec.FDate := Ctl.VDate(1);
                        if Wr = 90 then
                            G2 := 55;
                        if Wr = 91 then
                            Rec.Validate(FDate);
                        if Wr = 92 then
                            Rec.Validate(FDate, Ctl.VDate(2));
                    end;
                }
                field(FL; Rec.FL)
                {
                    ApplicationArea = All;
                    trigger OnValidate()
                    var
                        Wr: Integer;
                    begin
                        Ctl.Log('c:Int=' + Format(Rec.FL, 0, 9));
                        Wr := Ctl.Pick('c');
                        if Wr = -1 then
                            Error('second');
                        if (Wr > 0) and (Wr < 90) or (Wr > 100) then
                            Rec.FL := Ctl.VInt(Wr);
                        if Ctl.Restore(Wr) then
                            Rec.FL := Ctl.VInt(1);
                        if Wr = 90 then
                            G2 := 55;
                    end;
                    trigger OnLookup(var Text: Text): Boolean
                    begin
                        Ctl.Log('lookup');
                        Text := '5';
                        exit(true);
                    end;
                    trigger OnAssistEdit()
                    begin
                        Ctl.Log('assist');
                        Rec.FL := 5;
                    end;
                    trigger OnDrillDown()
                    begin
                        Ctl.Log('drill');
                        Rec.FL := 5;
                    end;
                }
                field(EInt; GInt + 0)
                {
                    ApplicationArea = All;
                    trigger OnValidate()
                    var
                        Wr: Integer;
                    begin
                        Ctl.Log('c:E=' + Format(GInt));
                        Wr := Ctl.Pick('c');
                        if Wr = 2 then
                            GInt := 7;
                    end;
                }
            }
        }
    }

    trigger OnOpenPage()
    begin
        if Ctl.IsPreset() then begin
            GBool := Ctl.VBool(Ctl.PresetW());
            GInt := Ctl.VInt(Ctl.PresetW());
            GDec := Ctl.VDec(Ctl.PresetW());
            GCode := Ctl.VCode(Ctl.PresetW());
            GText := Ctl.VText(Ctl.PresetW());
            GOpt := Ctl.VOpt(Ctl.PresetW());
            GEnum := Ctl.VEnum(Ctl.PresetW());
            GDate := Ctl.VDate(Ctl.PresetW());
        end;
    end;

    var
        GBool: Boolean;
        GInt: Integer;
        GDec: Decimal;
        GCode: Code[20];
        GText: Text[50];
        GOpt: Option A,B,C,D;
        GEnum: Enum "OVR Enum";
        GDate: Date;
        G2: Integer;
        GL: Integer;
        GR: Code[20];
        Ctl: Codeunit "OVR Ctl";
}

page 60808 "OVR Part"
{
    PageType = ListPart;
    SourceTable = "OVR Row";
    ApplicationArea = All;
    layout
    {
        area(Content)
        {
            repeater(R)
            {
                field(VInt; GInt)
                {
                    ApplicationArea = All;
                    trigger OnValidate()
                    var
                        Wr: Integer;
                    begin
                        Ctl.Log('c:Int=' + Format(GInt, 0, 9));
                        Wr := Ctl.Pick('c');
                        if Wr = -1 then
                            Error('second');
                        if (Wr > 0) and (Wr < 90) or (Wr > 100) then
                            GInt := Ctl.VInt(Wr);
                        if Ctl.Restore(Wr) then
                            GInt := Ctl.VInt(1);
                        if Wr = 90 then
                            G2 := 55;
                    end;
                }
                field(FInt; Rec.FInt)
                {
                    ApplicationArea = All;
                    trigger OnValidate()
                    var
                        Wr: Integer;
                    begin
                        Ctl.Log('c:Int=' + Format(Rec.FInt, 0, 9) + '(x' + Format(xRec.FInt, 0, 9) + ')');
                        Wr := Ctl.Pick('c');
                        if Wr = -1 then
                            Error('second');
                        if (Wr > 0) and (Wr < 90) or (Wr > 100) then
                            Rec.FInt := Ctl.VInt(Wr);
                        if Ctl.Restore(Wr) then
                            Rec.FInt := Ctl.VInt(1);
                        if Wr = 90 then
                            G2 := 55;
                        if Wr = 91 then
                            Rec.Validate(FInt);
                        if Wr = 92 then
                            Rec.Validate(FInt, Ctl.VInt(2));
                    end;
                }
            }
        }
    }

    trigger OnOpenPage()
    begin
        if Ctl.IsPreset() then begin
            GBool := Ctl.VBool(Ctl.PresetW());
            GInt := Ctl.VInt(Ctl.PresetW());
            GDec := Ctl.VDec(Ctl.PresetW());
            GCode := Ctl.VCode(Ctl.PresetW());
            GText := Ctl.VText(Ctl.PresetW());
            GOpt := Ctl.VOpt(Ctl.PresetW());
            GEnum := Ctl.VEnum(Ctl.PresetW());
            GDate := Ctl.VDate(Ctl.PresetW());
        end;
    end;

    var
        GBool: Boolean;
        GInt: Integer;
        GDec: Decimal;
        GCode: Code[20];
        GText: Text[50];
        GOpt: Option A,B,C,D;
        GEnum: Enum "OVR Enum";
        GDate: Date;
        G2: Integer;
        GL: Integer;
        GR: Code[20];
        Ctl: Codeunit "OVR Ctl";
}

page 60809 "OVR Host"
{
    PageType = Card;
    ApplicationArea = All;
    layout
    {
        area(Content)
        {
            part(P; "OVR Part") { ApplicationArea = All; }
        }
    }
}

page 60810 "OVR Std Dialog"
{
    PageType = StandardDialog;
    SourceTable = "OVR Row";
    ApplicationArea = All;
    layout
    {
        area(Content)
        {
            group(G)
            {
                field(VInt; GInt)
                {
                    ApplicationArea = All;
                    trigger OnValidate()
                    var
                        Wr: Integer;
                    begin
                        Ctl.Log('c:Int=' + Format(GInt, 0, 9));
                        Wr := Ctl.Pick('c');
                        if Wr = -1 then
                            Error('second');
                        if (Wr > 0) and (Wr < 90) or (Wr > 100) then
                            GInt := Ctl.VInt(Wr);
                        if Ctl.Restore(Wr) then
                            GInt := Ctl.VInt(1);
                        if Wr = 90 then
                            G2 := 55;
                    end;
                }
                field(FInt; Rec.FInt)
                {
                    ApplicationArea = All;
                    trigger OnValidate()
                    var
                        Wr: Integer;
                    begin
                        Ctl.Log('c:Int=' + Format(Rec.FInt, 0, 9) + '(x' + Format(xRec.FInt, 0, 9) + ')');
                        Wr := Ctl.Pick('c');
                        if Wr = -1 then
                            Error('second');
                        if (Wr > 0) and (Wr < 90) or (Wr > 100) then
                            Rec.FInt := Ctl.VInt(Wr);
                        if Ctl.Restore(Wr) then
                            Rec.FInt := Ctl.VInt(1);
                        if Wr = 90 then
                            G2 := 55;
                        if Wr = 91 then
                            Rec.Validate(FInt);
                        if Wr = 92 then
                            Rec.Validate(FInt, Ctl.VInt(2));
                    end;
                }
            }
        }
    }

    trigger OnOpenPage()
    begin
        if Ctl.IsPreset() then begin
            GBool := Ctl.VBool(Ctl.PresetW());
            GInt := Ctl.VInt(Ctl.PresetW());
            GDec := Ctl.VDec(Ctl.PresetW());
            GCode := Ctl.VCode(Ctl.PresetW());
            GText := Ctl.VText(Ctl.PresetW());
            GOpt := Ctl.VOpt(Ctl.PresetW());
            GEnum := Ctl.VEnum(Ctl.PresetW());
            GDate := Ctl.VDate(Ctl.PresetW());
        end;
    end;

    var
        GBool: Boolean;
        GInt: Integer;
        GDec: Decimal;
        GCode: Code[20];
        GText: Text[50];
        GOpt: Option A,B,C,D;
        GEnum: Enum "OVR Enum";
        GDate: Date;
        G2: Integer;
        GL: Integer;
        GR: Code[20];
        Ctl: Codeunit "OVR Ctl";
}

page 60815 "OVR Work"
{
    PageType = Worksheet;
    SourceTable = "OVR Row";
    ApplicationArea = All;
    layout
    {
        area(Content)
        {
            repeater(R)
            {
                field(VInt; GInt)
                {
                    ApplicationArea = All;
                    trigger OnValidate()
                    var
                        Wr: Integer;
                    begin
                        Ctl.Log('c:Int=' + Format(GInt, 0, 9));
                        Wr := Ctl.Pick('c');
                        if Wr = -1 then
                            Error('second');
                        if (Wr > 0) and (Wr < 90) or (Wr > 100) then
                            GInt := Ctl.VInt(Wr);
                        if Ctl.Restore(Wr) then
                            GInt := Ctl.VInt(1);
                        if Wr = 90 then
                            G2 := 55;
                    end;
                }
                field(FInt; Rec.FInt)
                {
                    ApplicationArea = All;
                    trigger OnValidate()
                    var
                        Wr: Integer;
                    begin
                        Ctl.Log('c:Int=' + Format(Rec.FInt, 0, 9) + '(x' + Format(xRec.FInt, 0, 9) + ')');
                        Wr := Ctl.Pick('c');
                        if Wr = -1 then
                            Error('second');
                        if (Wr > 0) and (Wr < 90) or (Wr > 100) then
                            Rec.FInt := Ctl.VInt(Wr);
                        if Ctl.Restore(Wr) then
                            Rec.FInt := Ctl.VInt(1);
                        if Wr = 90 then
                            G2 := 55;
                        if Wr = 91 then
                            Rec.Validate(FInt);
                        if Wr = 92 then
                            Rec.Validate(FInt, Ctl.VInt(2));
                    end;
                }
            }
        }
    }

    trigger OnOpenPage()
    begin
        if Ctl.IsPreset() then begin
            GBool := Ctl.VBool(Ctl.PresetW());
            GInt := Ctl.VInt(Ctl.PresetW());
            GDec := Ctl.VDec(Ctl.PresetW());
            GCode := Ctl.VCode(Ctl.PresetW());
            GText := Ctl.VText(Ctl.PresetW());
            GOpt := Ctl.VOpt(Ctl.PresetW());
            GEnum := Ctl.VEnum(Ctl.PresetW());
            GDate := Ctl.VDate(Ctl.PresetW());
        end;
    end;

    var
        GBool: Boolean;
        GInt: Integer;
        GDec: Decimal;
        GCode: Code[20];
        GText: Text[50];
        GOpt: Option A,B,C,D;
        GEnum: Enum "OVR Enum";
        GDate: Date;
        G2: Integer;
        GL: Integer;
        GR: Code[20];
        Ctl: Codeunit "OVR Ctl";
}

page 60816 "OVR CPart"
{
    PageType = CardPart;
    SourceTable = "OVR Row";
    ApplicationArea = All;
    layout
    {
        area(Content)
        {
            group(G)
            {
                field(VInt; GInt)
                {
                    ApplicationArea = All;
                    trigger OnValidate()
                    var
                        Wr: Integer;
                    begin
                        Ctl.Log('c:Int=' + Format(GInt, 0, 9));
                        Wr := Ctl.Pick('c');
                        if Wr = -1 then
                            Error('second');
                        if (Wr > 0) and (Wr < 90) or (Wr > 100) then
                            GInt := Ctl.VInt(Wr);
                        if Ctl.Restore(Wr) then
                            GInt := Ctl.VInt(1);
                        if Wr = 90 then
                            G2 := 55;
                    end;
                }
                field(FInt; Rec.FInt)
                {
                    ApplicationArea = All;
                    trigger OnValidate()
                    var
                        Wr: Integer;
                    begin
                        Ctl.Log('c:Int=' + Format(Rec.FInt, 0, 9) + '(x' + Format(xRec.FInt, 0, 9) + ')');
                        Wr := Ctl.Pick('c');
                        if Wr = -1 then
                            Error('second');
                        if (Wr > 0) and (Wr < 90) or (Wr > 100) then
                            Rec.FInt := Ctl.VInt(Wr);
                        if Ctl.Restore(Wr) then
                            Rec.FInt := Ctl.VInt(1);
                        if Wr = 90 then
                            G2 := 55;
                        if Wr = 91 then
                            Rec.Validate(FInt);
                        if Wr = 92 then
                            Rec.Validate(FInt, Ctl.VInt(2));
                    end;
                }
            }
        }
    }

    trigger OnOpenPage()
    begin
        if Ctl.IsPreset() then begin
            GBool := Ctl.VBool(Ctl.PresetW());
            GInt := Ctl.VInt(Ctl.PresetW());
            GDec := Ctl.VDec(Ctl.PresetW());
            GCode := Ctl.VCode(Ctl.PresetW());
            GText := Ctl.VText(Ctl.PresetW());
            GOpt := Ctl.VOpt(Ctl.PresetW());
            GEnum := Ctl.VEnum(Ctl.PresetW());
            GDate := Ctl.VDate(Ctl.PresetW());
        end;
    end;

    var
        GBool: Boolean;
        GInt: Integer;
        GDec: Decimal;
        GCode: Code[20];
        GText: Text[50];
        GOpt: Option A,B,C,D;
        GEnum: Enum "OVR Enum";
        GDate: Date;
        G2: Integer;
        GL: Integer;
        GR: Code[20];
        Ctl: Codeunit "OVR Ctl";
}

page 60817 "OVR HostC"
{
    PageType = Card;
    ApplicationArea = All;
    layout
    {
        area(Content)
        {
            part(P; "OVR CPart") { ApplicationArea = All; }
        }
    }
}

page 60818 "OVR Doc"
{
    PageType = Document;
    SourceTable = "OVR Row";
    ApplicationArea = All;
    layout
    {
        area(Content)
        {
            group(G)
            {
                field(VInt; GInt)
                {
                    ApplicationArea = All;
                    trigger OnValidate()
                    var
                        Wr: Integer;
                    begin
                        Ctl.Log('c:Int=' + Format(GInt, 0, 9));
                        Wr := Ctl.Pick('c');
                        if Wr = -1 then
                            Error('second');
                        if (Wr > 0) and (Wr < 90) or (Wr > 100) then
                            GInt := Ctl.VInt(Wr);
                        if Ctl.Restore(Wr) then
                            GInt := Ctl.VInt(1);
                        if Wr = 90 then
                            G2 := 55;
                    end;
                }
                field(FInt; Rec.FInt)
                {
                    ApplicationArea = All;
                    trigger OnValidate()
                    var
                        Wr: Integer;
                    begin
                        Ctl.Log('c:Int=' + Format(Rec.FInt, 0, 9) + '(x' + Format(xRec.FInt, 0, 9) + ')');
                        Wr := Ctl.Pick('c');
                        if Wr = -1 then
                            Error('second');
                        if (Wr > 0) and (Wr < 90) or (Wr > 100) then
                            Rec.FInt := Ctl.VInt(Wr);
                        if Ctl.Restore(Wr) then
                            Rec.FInt := Ctl.VInt(1);
                        if Wr = 90 then
                            G2 := 55;
                        if Wr = 91 then
                            Rec.Validate(FInt);
                        if Wr = 92 then
                            Rec.Validate(FInt, Ctl.VInt(2));
                    end;
                }
            }
        }
    }

    trigger OnOpenPage()
    begin
        if Ctl.IsPreset() then begin
            GBool := Ctl.VBool(Ctl.PresetW());
            GInt := Ctl.VInt(Ctl.PresetW());
            GDec := Ctl.VDec(Ctl.PresetW());
            GCode := Ctl.VCode(Ctl.PresetW());
            GText := Ctl.VText(Ctl.PresetW());
            GOpt := Ctl.VOpt(Ctl.PresetW());
            GEnum := Ctl.VEnum(Ctl.PresetW());
            GDate := Ctl.VDate(Ctl.PresetW());
        end;
    end;

    var
        GBool: Boolean;
        GInt: Integer;
        GDec: Decimal;
        GCode: Code[20];
        GText: Text[50];
        GOpt: Option A,B,C,D;
        GEnum: Enum "OVR Enum";
        GDate: Date;
        G2: Integer;
        GL: Integer;
        GR: Code[20];
        Ctl: Codeunit "OVR Ctl";
}

page 60819 "OVR Nav"
{
    PageType = NavigatePage;
    SourceTable = "OVR Row";
    ApplicationArea = All;
    layout
    {
        area(Content)
        {
            group(G)
            {
                field(VInt; GInt)
                {
                    ApplicationArea = All;
                    trigger OnValidate()
                    var
                        Wr: Integer;
                    begin
                        Ctl.Log('c:Int=' + Format(GInt, 0, 9));
                        Wr := Ctl.Pick('c');
                        if Wr = -1 then
                            Error('second');
                        if (Wr > 0) and (Wr < 90) or (Wr > 100) then
                            GInt := Ctl.VInt(Wr);
                        if Ctl.Restore(Wr) then
                            GInt := Ctl.VInt(1);
                        if Wr = 90 then
                            G2 := 55;
                    end;
                }
                field(FInt; Rec.FInt)
                {
                    ApplicationArea = All;
                    trigger OnValidate()
                    var
                        Wr: Integer;
                    begin
                        Ctl.Log('c:Int=' + Format(Rec.FInt, 0, 9) + '(x' + Format(xRec.FInt, 0, 9) + ')');
                        Wr := Ctl.Pick('c');
                        if Wr = -1 then
                            Error('second');
                        if (Wr > 0) and (Wr < 90) or (Wr > 100) then
                            Rec.FInt := Ctl.VInt(Wr);
                        if Ctl.Restore(Wr) then
                            Rec.FInt := Ctl.VInt(1);
                        if Wr = 90 then
                            G2 := 55;
                        if Wr = 91 then
                            Rec.Validate(FInt);
                        if Wr = 92 then
                            Rec.Validate(FInt, Ctl.VInt(2));
                    end;
                }
            }
        }
    }

    trigger OnOpenPage()
    begin
        if Ctl.IsPreset() then begin
            GBool := Ctl.VBool(Ctl.PresetW());
            GInt := Ctl.VInt(Ctl.PresetW());
            GDec := Ctl.VDec(Ctl.PresetW());
            GCode := Ctl.VCode(Ctl.PresetW());
            GText := Ctl.VText(Ctl.PresetW());
            GOpt := Ctl.VOpt(Ctl.PresetW());
            GEnum := Ctl.VEnum(Ctl.PresetW());
            GDate := Ctl.VDate(Ctl.PresetW());
        end;
    end;

    var
        GBool: Boolean;
        GInt: Integer;
        GDec: Decimal;
        GCode: Code[20];
        GText: Text[50];
        GOpt: Option A,B,C,D;
        GEnum: Enum "OVR Enum";
        GDate: Date;
        G2: Integer;
        GL: Integer;
        GR: Code[20];
        Ctl: Codeunit "OVR Ctl";
}

page 60820 "OVR Plus"
{
    PageType = ListPlus;
    SourceTable = "OVR Row";
    ApplicationArea = All;
    layout
    {
        area(Content)
        {
            group(G)
            {
                field(VInt; GInt)
                {
                    ApplicationArea = All;
                    trigger OnValidate()
                    var
                        Wr: Integer;
                    begin
                        Ctl.Log('c:Int=' + Format(GInt, 0, 9));
                        Wr := Ctl.Pick('c');
                        if Wr = -1 then
                            Error('second');
                        if (Wr > 0) and (Wr < 90) or (Wr > 100) then
                            GInt := Ctl.VInt(Wr);
                        if Ctl.Restore(Wr) then
                            GInt := Ctl.VInt(1);
                        if Wr = 90 then
                            G2 := 55;
                    end;
                }
                field(FInt; Rec.FInt)
                {
                    ApplicationArea = All;
                    trigger OnValidate()
                    var
                        Wr: Integer;
                    begin
                        Ctl.Log('c:Int=' + Format(Rec.FInt, 0, 9) + '(x' + Format(xRec.FInt, 0, 9) + ')');
                        Wr := Ctl.Pick('c');
                        if Wr = -1 then
                            Error('second');
                        if (Wr > 0) and (Wr < 90) or (Wr > 100) then
                            Rec.FInt := Ctl.VInt(Wr);
                        if Ctl.Restore(Wr) then
                            Rec.FInt := Ctl.VInt(1);
                        if Wr = 90 then
                            G2 := 55;
                        if Wr = 91 then
                            Rec.Validate(FInt);
                        if Wr = 92 then
                            Rec.Validate(FInt, Ctl.VInt(2));
                    end;
                }
            }
        }
    }

    trigger OnOpenPage()
    begin
        if Ctl.IsPreset() then begin
            GBool := Ctl.VBool(Ctl.PresetW());
            GInt := Ctl.VInt(Ctl.PresetW());
            GDec := Ctl.VDec(Ctl.PresetW());
            GCode := Ctl.VCode(Ctl.PresetW());
            GText := Ctl.VText(Ctl.PresetW());
            GOpt := Ctl.VOpt(Ctl.PresetW());
            GEnum := Ctl.VEnum(Ctl.PresetW());
            GDate := Ctl.VDate(Ctl.PresetW());
        end;
    end;

    var
        GBool: Boolean;
        GInt: Integer;
        GDec: Decimal;
        GCode: Code[20];
        GText: Text[50];
        GOpt: Option A,B,C,D;
        GEnum: Enum "OVR Enum";
        GDate: Date;
        G2: Integer;
        GL: Integer;
        GR: Code[20];
        Ctl: Codeunit "OVR Ctl";
}

page 60822 "OVR List Temp"
{
    PageType = List;
    SourceTable = "OVR Row";
    SourceTableTemporary = true;
    ApplicationArea = All;
    layout
    {
        area(Content)
        {
            repeater(R)
            {
                field(VInt; GInt)
                {
                    ApplicationArea = All;
                    trigger OnValidate()
                    var
                        Wr: Integer;
                    begin
                        Ctl.Log('c:Int=' + Format(GInt, 0, 9));
                        Wr := Ctl.Pick('c');
                        if Wr = -1 then
                            Error('second');
                        if (Wr > 0) and (Wr < 90) or (Wr > 100) then
                            GInt := Ctl.VInt(Wr);
                        if Ctl.Restore(Wr) then
                            GInt := Ctl.VInt(1);
                        if Wr = 90 then
                            G2 := 55;
                    end;
                }
                field(FInt; Rec.FInt)
                {
                    ApplicationArea = All;
                    trigger OnValidate()
                    var
                        Wr: Integer;
                    begin
                        Ctl.Log('c:Int=' + Format(Rec.FInt, 0, 9) + '(x' + Format(xRec.FInt, 0, 9) + ')');
                        Wr := Ctl.Pick('c');
                        if Wr = -1 then
                            Error('second');
                        if (Wr > 0) and (Wr < 90) or (Wr > 100) then
                            Rec.FInt := Ctl.VInt(Wr);
                        if Ctl.Restore(Wr) then
                            Rec.FInt := Ctl.VInt(1);
                        if Wr = 90 then
                            G2 := 55;
                        if Wr = 91 then
                            Rec.Validate(FInt);
                        if Wr = 92 then
                            Rec.Validate(FInt, Ctl.VInt(2));
                    end;
                }
            }
        }
    }

    trigger OnOpenPage()
    begin
        Rec.ID := 1;
        if Ctl.IsPreset() then begin
            Rec.FBool := Ctl.VBool(Ctl.PresetW());
            Rec.FInt := Ctl.VInt(Ctl.PresetW());
            Rec.FDec := Ctl.VDec(Ctl.PresetW());
            Rec.FCode := Ctl.VCode(Ctl.PresetW());
            Rec.FText := Ctl.VText(Ctl.PresetW());
            Rec.FOpt := Ctl.VOpt(Ctl.PresetW());
            Rec.FEnum := Ctl.VEnum(Ctl.PresetW());
            Rec.FDate := Ctl.VDate(Ctl.PresetW());
        end;
        Rec.Insert();
        if Ctl.IsPreset() then begin
            GBool := Ctl.VBool(Ctl.PresetW());
            GInt := Ctl.VInt(Ctl.PresetW());
            GDec := Ctl.VDec(Ctl.PresetW());
            GCode := Ctl.VCode(Ctl.PresetW());
            GText := Ctl.VText(Ctl.PresetW());
            GOpt := Ctl.VOpt(Ctl.PresetW());
            GEnum := Ctl.VEnum(Ctl.PresetW());
            GDate := Ctl.VDate(Ctl.PresetW());
        end;
    end;

    var
        GBool: Boolean;
        GInt: Integer;
        GDec: Decimal;
        GCode: Code[20];
        GText: Text[50];
        GOpt: Option A,B,C,D;
        GEnum: Enum "OVR Enum";
        GDate: Date;
        G2: Integer;
        GL: Integer;
        GR: Code[20];
        Ctl: Codeunit "OVR Ctl";
}
