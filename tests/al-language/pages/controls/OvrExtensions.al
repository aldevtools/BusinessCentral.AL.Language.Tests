// BC Documentation: https://learn.microsoft.com/dynamics365/business-central/dev-itpro/developer/triggers-auto/pagefield/devenv-onvalidate-pagefield-trigger
// Scope: which TestPage SetValue runs the OnValidate chain a second time, when a trigger writes the value the control
// held before SetValue.
// Fixtures used: the pages and reports with a page or report extension, request pages,
// and the page event subscribers.
page 60811 "OVR CardX"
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

    protected var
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

page 60812 "OVR ListX"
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

    protected var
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

pageextension 60800 "OVR CardX Ext" extends "OVR CardX"
{
    layout
    {
        modify(VInt)
        {
            trigger OnBeforeValidate()
            var
                Wr: Integer;
            begin
                Ctl.Log('eb:Int=' + Format(GInt, 0, 9));
                Wr := Ctl.Pick('eb');
                if Wr = -1 then
                    Error('second');
                if (Wr > 0) and (Wr < 90) or (Wr > 100) then
                    GInt := Ctl.VInt(Wr);
                if Ctl.Restore(Wr) then
                    GInt := Ctl.VInt(1);
                if Wr = 90 then
                    G2 := 55;
            end;
            trigger OnAfterValidate()
            var
                Wr: Integer;
            begin
                Ctl.Log('ea:Int=' + Format(GInt, 0, 9));
                Wr := Ctl.Pick('ea');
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
        modify(FInt)
        {
            trigger OnBeforeValidate()
            var
                Wr: Integer;
            begin
                Ctl.Log('eb:Int=' + Format(Rec.FInt, 0, 9) + '(x' + Format(xRec.FInt, 0, 9) + ')');
                Wr := Ctl.Pick('eb');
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
            trigger OnAfterValidate()
            var
                Wr: Integer;
            begin
                Ctl.Log('ea:Int=' + Format(Rec.FInt, 0, 9) + '(x' + Format(xRec.FInt, 0, 9) + ')');
                Wr := Ctl.Pick('ea');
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

    var
        Ctl: Codeunit "OVR Ctl";
}

pageextension 60801 "OVR ListX Ext" extends "OVR ListX"
{
    layout
    {
        modify(VInt)
        {
            trigger OnBeforeValidate()
            var
                Wr: Integer;
            begin
                Ctl.Log('eb:Int=' + Format(GInt, 0, 9));
                Wr := Ctl.Pick('eb');
                if Wr = -1 then
                    Error('second');
                if (Wr > 0) and (Wr < 90) or (Wr > 100) then
                    GInt := Ctl.VInt(Wr);
                if Ctl.Restore(Wr) then
                    GInt := Ctl.VInt(1);
                if Wr = 90 then
                    G2 := 55;
            end;
            trigger OnAfterValidate()
            var
                Wr: Integer;
            begin
                Ctl.Log('ea:Int=' + Format(GInt, 0, 9));
                Wr := Ctl.Pick('ea');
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
        modify(FInt)
        {
            trigger OnBeforeValidate()
            var
                Wr: Integer;
            begin
                Ctl.Log('eb:Int=' + Format(Rec.FInt, 0, 9) + '(x' + Format(xRec.FInt, 0, 9) + ')');
                Wr := Ctl.Pick('eb');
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
            trigger OnAfterValidate()
            var
                Wr: Integer;
            begin
                Ctl.Log('ea:Int=' + Format(Rec.FInt, 0, 9) + '(x' + Format(xRec.FInt, 0, 9) + ')');
                Wr := Ctl.Pick('ea');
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

    var
        Ctl: Codeunit "OVR Ctl";
}

report 60800 "OVR Rep"
{
    ProcessingOnly = true;
    ApplicationArea = All;
    requestpage
    {
        SourceTable = "OVR Row";
        layout
        {
            area(Content)
            {
                group(G)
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
                    field(VDec; GDec)
                    {
                        ApplicationArea = All;
                        trigger OnValidate()
                        var
                            Wr: Integer;
                        begin
                            Ctl.Log('c:Dec=' + Format(GDec, 0, 9));
                            Wr := Ctl.Pick('c');
                            if Wr = -1 then
                                Error('second');
                            if (Wr > 0) and (Wr < 90) or (Wr > 100) then
                                GDec := Ctl.VDec(Wr);
                            if Ctl.Restore(Wr) then
                                GDec := Ctl.VDec(1);
                            if Wr = 90 then
                                G2 := 55;
                        end;
                    }
                    field(VCode; GCode)
                    {
                        ApplicationArea = All;
                        trigger OnValidate()
                        var
                            Wr: Integer;
                        begin
                            Ctl.Log('c:Code=' + Format(GCode, 0, 9));
                            Wr := Ctl.Pick('c');
                            if Wr = -1 then
                                Error('second');
                            if (Wr > 0) and (Wr < 90) or (Wr > 100) then
                                GCode := Ctl.VCode(Wr);
                            if Ctl.Restore(Wr) then
                                GCode := Ctl.VCode(1);
                            if Wr = 90 then
                                G2 := 55;
                        end;
                    }
                    field(VText; GText)
                    {
                        ApplicationArea = All;
                        trigger OnValidate()
                        var
                            Wr: Integer;
                        begin
                            Ctl.Log('c:Text=' + Format(GText, 0, 9));
                            Wr := Ctl.Pick('c');
                            if Wr = -1 then
                                Error('second');
                            if (Wr > 0) and (Wr < 90) or (Wr > 100) then
                                GText := Ctl.VText(Wr);
                            if Ctl.Restore(Wr) then
                                GText := Ctl.VText(1);
                            if Wr = 90 then
                                G2 := 55;
                        end;
                    }
                    field(VOpt; GOpt)
                    {
                        ApplicationArea = All;
                        trigger OnValidate()
                        var
                            Wr: Integer;
                        begin
                            Ctl.Log('c:Opt=' + Format(GOpt, 0, 9));
                            Wr := Ctl.Pick('c');
                            if Wr = -1 then
                                Error('second');
                            if (Wr > 0) and (Wr < 90) or (Wr > 100) then
                                GOpt := Ctl.VOpt(Wr);
                            if Ctl.Restore(Wr) then
                                GOpt := Ctl.VOpt(1);
                            if Wr = 90 then
                                G2 := 55;
                        end;
                    }
                    field(VEnum; GEnum)
                    {
                        ApplicationArea = All;
                        trigger OnValidate()
                        var
                            Wr: Integer;
                        begin
                            Ctl.Log('c:Enum=' + Format(GEnum, 0, 9));
                            Wr := Ctl.Pick('c');
                            if Wr = -1 then
                                Error('second');
                            if (Wr > 0) and (Wr < 90) or (Wr > 100) then
                                GEnum := Ctl.VEnum(Wr);
                            if Ctl.Restore(Wr) then
                                GEnum := Ctl.VEnum(1);
                            if Wr = 90 then
                                G2 := 55;
                        end;
                    }
                    field(VDate; GDate)
                    {
                        ApplicationArea = All;
                        trigger OnValidate()
                        var
                            Wr: Integer;
                        begin
                            Ctl.Log('c:Date=' + Format(GDate, 0, 9));
                            Wr := Ctl.Pick('c');
                            if Wr = -1 then
                                Error('second');
                            if (Wr > 0) and (Wr < 90) or (Wr > 100) then
                                GDate := Ctl.VDate(Wr);
                            if Ctl.Restore(Wr) then
                                GDate := Ctl.VDate(1);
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
                    field(X2; G2)
                    {
                        ApplicationArea = All;
                        trigger OnValidate()
                        var
                            Wr: Integer;
                        begin
                            Ctl.Log('x2=' + Format(G2));
                        end;
                    }
                    field(VL; GL)
                    {
                        ApplicationArea = All;
                        trigger OnValidate()
                        var
                            Wr: Integer;
                        begin
                            Ctl.Log('c:Int=' + Format(GL, 0, 9));
                            Wr := Ctl.Pick('c');
                            if Wr = -1 then
                                Error('second');
                            if (Wr > 0) and (Wr < 90) or (Wr > 100) then
                                GL := Ctl.VInt(Wr);
                            if Ctl.Restore(Wr) then
                                GL := Ctl.VInt(1);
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
                            GL := 5;
                        end;
                        trigger OnDrillDown()
                        begin
                            Ctl.Log('drill');
                            GL := 5;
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
            if Rec.Get(1) then;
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
    }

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

report 60801 "OVR RepX"
{
    ProcessingOnly = true;
    ApplicationArea = All;
    requestpage
    {
        SourceTable = "OVR Row";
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
                }
            }
        }

        trigger OnOpenPage()
        begin
            if Rec.Get(1) then;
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
    }

    protected var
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

report 60802 "OVR RepNS"
{
    ProcessingOnly = true;
    ApplicationArea = All;
    requestpage
    {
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
    }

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

reportextension 60800 "OVR RepX Ext" extends "OVR RepX"
{
    requestpage
    {
        layout
        {
            modify(VInt)
            {
                trigger OnBeforeValidate()
                var
                    Wr: Integer;
                begin
                    Ctl.Log('eb:Int=' + Format(GInt, 0, 9));
                    Wr := Ctl.Pick('eb');
                    if Wr = -1 then
                        Error('second');
                    if (Wr > 0) and (Wr < 90) or (Wr > 100) then
                        GInt := Ctl.VInt(Wr);
                    if Ctl.Restore(Wr) then
                        GInt := Ctl.VInt(1);
                    if Wr = 90 then
                        G2 := 55;
                end;
                trigger OnAfterValidate()
                var
                    Wr: Integer;
                begin
                    Ctl.Log('ea:Int=' + Format(GInt, 0, 9));
                    Wr := Ctl.Pick('ea');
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
        }
    }

    var
        Ctl: Codeunit "OVR Ctl";
}

codeunit 60804 "OVR Subs"
{
    [EventSubscriber(ObjectType::Page, Page::"OVR CardX", 'OnBeforeValidateEvent', 'VInt', false, false)]
    local procedure sbVInt(var Rec: Record "OVR Row"; var xRec: Record "OVR Row")
    var
        Wr: Integer;
    begin
        Ctl.Log('sb:Int=' + Format(Rec.FInt) + '(x' + Format(xRec.FInt) + ')');
        Wr := Ctl.Pick('sb');
        if Wr = -1 then
            Error('second');
        if (Wr > 0) and (Wr < 90) or (Wr > 100) then
            Rec.FInt := Ctl.VInt(Wr);
    end;

    [EventSubscriber(ObjectType::Page, Page::"OVR ListX", 'OnBeforeValidateEvent', 'VInt', false, false)]
    local procedure sbVIntL(var Rec: Record "OVR Row"; var xRec: Record "OVR Row")
    var
        Wr: Integer;
    begin
        Ctl.Log('sb:Int=' + Format(Rec.FInt) + '(x' + Format(xRec.FInt) + ')');
        Wr := Ctl.Pick('sb');
        if Wr = -1 then
            Error('second');
        if (Wr > 0) and (Wr < 90) or (Wr > 100) then
            Rec.FInt := Ctl.VInt(Wr);
    end;

    [EventSubscriber(ObjectType::Page, Page::"OVR CardX", 'OnAfterValidateEvent', 'VInt', false, false)]
    local procedure saVInt(var Rec: Record "OVR Row"; var xRec: Record "OVR Row")
    var
        Wr: Integer;
    begin
        Ctl.Log('sa:Int=' + Format(Rec.FInt) + '(x' + Format(xRec.FInt) + ')');
        Wr := Ctl.Pick('sa');
        if Wr = -1 then
            Error('second');
        if (Wr > 0) and (Wr < 90) or (Wr > 100) then
            Rec.FInt := Ctl.VInt(Wr);
    end;

    [EventSubscriber(ObjectType::Page, Page::"OVR ListX", 'OnAfterValidateEvent', 'VInt', false, false)]
    local procedure saVIntL(var Rec: Record "OVR Row"; var xRec: Record "OVR Row")
    var
        Wr: Integer;
    begin
        Ctl.Log('sa:Int=' + Format(Rec.FInt) + '(x' + Format(xRec.FInt) + ')');
        Wr := Ctl.Pick('sa');
        if Wr = -1 then
            Error('second');
        if (Wr > 0) and (Wr < 90) or (Wr > 100) then
            Rec.FInt := Ctl.VInt(Wr);
    end;

    [EventSubscriber(ObjectType::Page, Page::"OVR CardX", 'OnBeforeValidateEvent', 'FInt', false, false)]
    local procedure sbFInt(var Rec: Record "OVR Row"; var xRec: Record "OVR Row")
    var
        Wr: Integer;
    begin
        Ctl.Log('sb:Int=' + Format(Rec.FInt) + '(x' + Format(xRec.FInt) + ')');
        Wr := Ctl.Pick('sb');
        if Wr = -1 then
            Error('second');
        if (Wr > 0) and (Wr < 90) or (Wr > 100) then
            Rec.FInt := Ctl.VInt(Wr);
    end;

    [EventSubscriber(ObjectType::Page, Page::"OVR ListX", 'OnBeforeValidateEvent', 'FInt', false, false)]
    local procedure sbFIntL(var Rec: Record "OVR Row"; var xRec: Record "OVR Row")
    var
        Wr: Integer;
    begin
        Ctl.Log('sb:Int=' + Format(Rec.FInt) + '(x' + Format(xRec.FInt) + ')');
        Wr := Ctl.Pick('sb');
        if Wr = -1 then
            Error('second');
        if (Wr > 0) and (Wr < 90) or (Wr > 100) then
            Rec.FInt := Ctl.VInt(Wr);
    end;

    [EventSubscriber(ObjectType::Page, Page::"OVR CardX", 'OnAfterValidateEvent', 'FInt', false, false)]
    local procedure saFInt(var Rec: Record "OVR Row"; var xRec: Record "OVR Row")
    var
        Wr: Integer;
    begin
        Ctl.Log('sa:Int=' + Format(Rec.FInt) + '(x' + Format(xRec.FInt) + ')');
        Wr := Ctl.Pick('sa');
        if Wr = -1 then
            Error('second');
        if (Wr > 0) and (Wr < 90) or (Wr > 100) then
            Rec.FInt := Ctl.VInt(Wr);
    end;

    [EventSubscriber(ObjectType::Page, Page::"OVR ListX", 'OnAfterValidateEvent', 'FInt', false, false)]
    local procedure saFIntL(var Rec: Record "OVR Row"; var xRec: Record "OVR Row")
    var
        Wr: Integer;
    begin
        Ctl.Log('sa:Int=' + Format(Rec.FInt) + '(x' + Format(xRec.FInt) + ')');
        Wr := Ctl.Pick('sa');
        if Wr = -1 then
            Error('second');
        if (Wr > 0) and (Wr < 90) or (Wr > 100) then
            Rec.FInt := Ctl.VInt(Wr);
    end;

    var
        Ctl: Codeunit "OVR Ctl";
}
