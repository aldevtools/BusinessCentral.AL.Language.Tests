// Objects of the xRec whole-topic probe (al-runner 6924, 9498, 9995; owner decision 2026-12-02: xRec as one topic).
// Scope: what xRec holds at every read site (table trigger, table extension trigger, trigger events, a codeunit that
// gets Rec and xRec by var and by value, a table procedure called after the operation), per origin of the record
// variable, operation and record kind. Every read site logs Rec and xRec into "LT XRM Log".
// Fixtures used: own objects 55400-55449 (this file), Probe Observer (codeunit 69160) in the test file.
table 55401 "LT XRM Row"
{
    DataClassification = CustomerContent;

    fields
    {
        field(1; K; Code[10]) { }
        field(2; FldA; Code[10])
        {
            trigger OnValidate()
            begin
                Log.Add('T.VA', Rec, xRec);
        if Log.GetMutate() = 'T.VA.proc' then
            AssignXRec();
                Helper.RowByVar('H.VA.var', Rec, xRec);
                Helper.RowByVal('H.VA.val', Rec, xRec);
            end;
        }
        field(3; FldB; Integer)
        {
            trigger OnValidate()
            begin
                Log.Add('T.VB', Rec, xRec);
            end;
        }
        field(4; FldC; Code[10]) { }
    }

    keys
    {
        key(PK; K) { Clustered = true; }
    }

    var
        Log: Codeunit "LT XRM Log";
        Helper: Codeunit "LT XRM Helper";

    trigger OnInsert()
    begin
        Log.Add('T.I', Rec, xRec);
        if Log.GetMutate() = 'T.I.proc' then
            AssignXRec();
    end;

    trigger OnModify()
    begin
        Log.Add('T.M', Rec, xRec);
        if Log.GetMutate() = 'T.M.proc' then
            AssignXRec();
        Helper.RowByVar('H.M.var', Rec, xRec);
        Helper.RowByVal('H.M.val', Rec, xRec);
    end;

    trigger OnDelete()
    begin
        Log.Add('T.D', Rec, xRec);
        if Log.GetMutate() = 'T.D.proc' then
            AssignXRec();
    end;

    trigger OnRename()
    begin
        Log.Add('T.R', Rec, xRec);
        if Log.GetMutate() = 'T.R.proc' then
            AssignXRec();
    end;

    procedure AssignXRec()
    begin
        xRec.FldC := 'PMUT';
        Log.Add('P.AX', Rec, xRec);
    end;

    procedure ReadX()
    begin
        Log.Add('P.X', Rec, xRec);
        Log.AddText('P.XK ' + xRec.K + '|' + xRec.FldA + '|' + Format(xRec.FldB) + '|' + xRec.FldC);
    end;
}

tableextension 55402 "LT XRM Row Ext" extends "LT XRM Row"
{
    fields
    {
        field(55400; E; Code[10])
        {
            DataClassification = CustomerContent;

            trigger OnValidate()
            begin
                Log.Add('E.VE', Rec, xRec);
            end;
        }
    }

    var
        Log: Codeunit "LT XRM Log";

    trigger OnBeforeInsert()
    begin
        Log.Add('E.BI', Rec, xRec);
    end;

    trigger OnInsert()
    begin
        Log.Add('E.I', Rec, xRec);
    end;

    trigger OnAfterInsert()
    begin
        Log.Add('E.AI', Rec, xRec);
    end;

    trigger OnBeforeModify()
    begin
        Log.Add('E.BM', Rec, xRec);
    end;

    trigger OnModify()
    begin
        Log.Add('E.M', Rec, xRec);
    end;

    trigger OnAfterModify()
    begin
        Log.Add('E.AM', Rec, xRec);
    end;

    trigger OnBeforeDelete()
    begin
        Log.Add('E.BD', Rec, xRec);
    end;

    trigger OnDelete()
    begin
        Log.Add('E.D', Rec, xRec);
    end;

    trigger OnAfterDelete()
    begin
        Log.Add('E.AD', Rec, xRec);
    end;

    trigger OnBeforeRename()
    begin
        Log.Add('E.BR', Rec, xRec);
    end;

    trigger OnRename()
    begin
        Log.Add('E.R', Rec, xRec);
    end;

    trigger OnAfterRename()
    begin
        Log.Add('E.AR', Rec, xRec);
    end;
}

tableextension 55405 "LT XRM Whole Cust Ext" extends Customer
{
    fields
    {
        field(55400; "LT XRM E"; Code[10])
        {
            DataClassification = CustomerContent;

            trigger OnValidate()
            begin
                if not Log.IsOn() then
                    exit;
                Log.Add('E.VE', Rec, xRec);
            end;
        }
    }

    var
        Log: Codeunit "LT XRM Log";

    trigger OnBeforeInsert()
    begin
        if not Log.IsOn() then
            exit;
        Log.Add('E.BI', Rec, xRec);
    end;

    trigger OnInsert()
    begin
        if not Log.IsOn() then
            exit;
        Log.Add('E.I', Rec, xRec);
    end;

    trigger OnAfterInsert()
    begin
        if not Log.IsOn() then
            exit;
        Log.Add('E.AI', Rec, xRec);
    end;

    trigger OnBeforeModify()
    begin
        if not Log.IsOn() then
            exit;
        Log.Add('E.BM', Rec, xRec);
    end;

    trigger OnModify()
    begin
        if not Log.IsOn() then
            exit;
        Log.Add('E.M', Rec, xRec);
    end;

    trigger OnAfterModify()
    begin
        if not Log.IsOn() then
            exit;
        Log.Add('E.AM', Rec, xRec);
    end;

    trigger OnBeforeDelete()
    begin
        if not Log.IsOn() then
            exit;
        Log.Add('E.BD', Rec, xRec);
    end;

    trigger OnDelete()
    begin
        if not Log.IsOn() then
            exit;
        Log.Add('E.D', Rec, xRec);
    end;

    trigger OnAfterDelete()
    begin
        if not Log.IsOn() then
            exit;
        Log.Add('E.AD', Rec, xRec);
    end;

    trigger OnBeforeRename()
    begin
        if not Log.IsOn() then
            exit;
        Log.Add('E.BR', Rec, xRec);
    end;

    trigger OnRename()
    begin
        if not Log.IsOn() then
            exit;
        Log.Add('E.R', Rec, xRec);
    end;

    trigger OnAfterRename()
    begin
        if not Log.IsOn() then
            exit;
        Log.Add('E.AR', Rec, xRec);
    end;
}

tableextension 55428 "LT XRM Cont Ext" extends Contact
{
    fields
    {
        field(55400; "LT XRM E"; Code[10])
        {
            DataClassification = CustomerContent;
        }
    }

    var
        Log: Codeunit "LT XRM Log";

    trigger OnBeforeInsert()
    var
        MaskR: Record Contact;
        MaskX: Record Contact;
    begin
        if not Log.IsOn() then
            exit;
        MaskR := Rec;
        MaskX := xRec;
        MaskR."No." := 'CTn';
        MaskX."No." := 'CTn';
        Log.Add('C.BI', MaskR, MaskX);
    end;

    trigger OnInsert()
    var
        MaskR: Record Contact;
        MaskX: Record Contact;
    begin
        if not Log.IsOn() then
            exit;
        MaskR := Rec;
        MaskX := xRec;
        MaskR."No." := 'CTn';
        MaskX."No." := 'CTn';
        Log.Add('C.I', MaskR, MaskX);
    end;

    trigger OnAfterInsert()
    var
        MaskR: Record Contact;
        MaskX: Record Contact;
    begin
        if not Log.IsOn() then
            exit;
        MaskR := Rec;
        MaskX := xRec;
        MaskR."No." := 'CTn';
        MaskX."No." := 'CTn';
        Log.Add('C.AI', MaskR, MaskX);
    end;

    trigger OnBeforeModify()
    var
        MaskR: Record Contact;
        MaskX: Record Contact;
    begin
        if not Log.IsOn() then
            exit;
        MaskR := Rec;
        MaskX := xRec;
        MaskR."No." := 'CTn';
        MaskX."No." := 'CTn';
        Log.Add('C.BM', MaskR, MaskX);
    end;

    trigger OnModify()
    var
        MaskR: Record Contact;
        MaskX: Record Contact;
    begin
        if not Log.IsOn() then
            exit;
        MaskR := Rec;
        MaskX := xRec;
        MaskR."No." := 'CTn';
        MaskX."No." := 'CTn';
        Log.Add('C.M', MaskR, MaskX);
    end;

    trigger OnAfterModify()
    var
        MaskR: Record Contact;
        MaskX: Record Contact;
    begin
        if not Log.IsOn() then
            exit;
        MaskR := Rec;
        MaskX := xRec;
        MaskR."No." := 'CTn';
        MaskX."No." := 'CTn';
        Log.Add('C.AM', MaskR, MaskX);
    end;

    trigger OnBeforeDelete()
    var
        MaskR: Record Contact;
        MaskX: Record Contact;
    begin
        if not Log.IsOn() then
            exit;
        MaskR := Rec;
        MaskX := xRec;
        MaskR."No." := 'CTn';
        MaskX."No." := 'CTn';
        Log.Add('C.BD', MaskR, MaskX);
    end;

    trigger OnDelete()
    var
        MaskR: Record Contact;
        MaskX: Record Contact;
    begin
        if not Log.IsOn() then
            exit;
        MaskR := Rec;
        MaskX := xRec;
        MaskR."No." := 'CTn';
        MaskX."No." := 'CTn';
        Log.Add('C.D', MaskR, MaskX);
    end;

    trigger OnAfterDelete()
    var
        MaskR: Record Contact;
        MaskX: Record Contact;
    begin
        if not Log.IsOn() then
            exit;
        MaskR := Rec;
        MaskX := xRec;
        MaskR."No." := 'CTn';
        MaskX."No." := 'CTn';
        Log.Add('C.AD', MaskR, MaskX);
    end;

    trigger OnBeforeRename()
    var
        MaskR: Record Contact;
        MaskX: Record Contact;
    begin
        if not Log.IsOn() then
            exit;
        MaskR := Rec;
        MaskX := xRec;
        MaskR."No." := 'CTn';
        MaskX."No." := 'CTn';
        Log.Add('C.BR', MaskR, MaskX);
    end;

    trigger OnRename()
    var
        MaskR: Record Contact;
        MaskX: Record Contact;
    begin
        if not Log.IsOn() then
            exit;
        MaskR := Rec;
        MaskX := xRec;
        MaskR."No." := 'CTn';
        MaskX."No." := 'CTn';
        Log.Add('C.R', MaskR, MaskX);
    end;

    trigger OnAfterRename()
    var
        MaskR: Record Contact;
        MaskX: Record Contact;
    begin
        if not Log.IsOn() then
            exit;
        MaskR := Rec;
        MaskX := xRec;
        MaskR."No." := 'CTn';
        MaskX."No." := 'CTn';
        Log.Add('C.AR', MaskR, MaskX);
    end;
}

tableextension 55406 "LT XRM SL Ext" extends "Sales Line"
{
    fields
    {
        field(55400; "LT XRM E"; Code[10])
        {
            DataClassification = CustomerContent;
        }
    }

    var
        Log: Codeunit "LT XRM Log";

    trigger OnBeforeInsert()
    begin
        if not Log.IsOn() then
            exit;
        Log.Add('E.BI', Rec, xRec);
    end;

    trigger OnInsert()
    begin
        if not Log.IsOn() then
            exit;
        HandleXrmLine(xRec, Quantity <> 0);
        HandleXrmLine2(xRec);
    end;

    trigger OnAfterInsert()
    begin
        if not Log.IsOn() then
            exit;
        Log.Add('E.AI', Rec, xRec);
    end;

    trigger OnBeforeModify()
    begin
        if not Log.IsOn() then
            exit;
        Log.Add('E.BM', Rec, xRec);
    end;

    trigger OnModify()
    begin
        if not Log.IsOn() then
            exit;
        HandleXrmLine(xRec, Quantity <> 0);
    end;

    trigger OnBeforeDelete()
    begin
        if not Log.IsOn() then
            exit;
        Log.Add('E.BD', Rec, xRec);
    end;

    trigger OnDelete()
    begin
        if not Log.IsOn() then
            exit;
        HandleXrmLine(xRec, Quantity <> 0);
        HandleXrmLine2(xRec);
    end;

    trigger OnAfterDelete()
    begin
        if not Log.IsOn() then
            exit;
        Log.Add('E.AD', Rec, xRec);
    end;

    procedure HandleXrmLine(var xSalesLine: Record "Sales Line"; Flag: Boolean)
    var
        Helper: Codeunit "LT XRM Helper";
    begin
        Helper.ReadSalesLine('E.P1 ' + Format(Flag), xSalesLine);
    end;

    procedure HandleXrmLine2(var xSalesLine: Record "Sales Line")
    var
        Helper: Codeunit "LT XRM Helper";
    begin
        Helper.ReadSalesLine('E.P2', xSalesLine);
    end;
}

table 55426 "LT XRM One"
{
    DataClassification = CustomerContent;

    fields
    {
        field(1; K; Code[10]) { }
        field(2; FldA; Code[10]) { }
    }

    keys
    {
        key(PK; K) { Clustered = true; }
    }

    var
        Log: Codeunit "LT XRM Log";

    trigger OnInsert()
    begin
        Log.Add('T.I', Rec, xRec);
    end;

    trigger OnDelete()
    begin
        Log.Add('T.D', Rec, xRec);
    end;
}

tableextension 55427 "LT XRM One Ext 1" extends "LT XRM One"
{
    var
        Log: Codeunit "LT XRM Log";

    trigger OnBeforeInsert()
    begin
        Log.Add('X1.BI', Rec, xRec);
    end;

    trigger OnInsert()
    begin
        XrmProc1(xRec);
    end;

    trigger OnAfterInsert()
    begin
        Log.Add('X1.AI', Rec, xRec);
    end;

    trigger OnBeforeDelete()
    begin
        Log.Add('X1.BD', Rec, xRec);
    end;

    trigger OnDelete()
    begin
        XrmProc1(xRec);
    end;

    trigger OnAfterDelete()
    begin
        Log.Add('X1.AD', Rec, xRec);
    end;

    procedure XrmProc1(var xR: Record "LT XRM One")
    var
        Helper: Codeunit "LT XRM Helper";
    begin
        if Log.GetMutate() = 'X1' then
            xR.FldA := 'MUT1';
        Helper.ReadOne('X1.P', xR);
    end;
}

table 55423 "LT XRM Two"
{
    DataClassification = CustomerContent;

    fields
    {
        field(1; K; Code[10]) { }
        field(2; FldA; Code[10]) { }
    }

    keys
    {
        key(PK; K) { Clustered = true; }
    }

    var
        Log: Codeunit "LT XRM Log";

    trigger OnInsert()
    begin
        Log.Add('T.I', Rec, xRec);
    end;

    trigger OnDelete()
    begin
        Log.Add('T.D', Rec, xRec);
    end;
}

tableextension 55424 "LT XRM Two Ext 1" extends "LT XRM Two"
{
    var
        Log: Codeunit "LT XRM Log";

    trigger OnBeforeInsert()
    begin
        Log.Add('X1.BI', Rec, xRec);
    end;

    trigger OnInsert()
    begin
        XrmProc1(xRec);
    end;

    trigger OnAfterInsert()
    begin
        Log.Add('X1.AI', Rec, xRec);
    end;

    trigger OnBeforeDelete()
    begin
        Log.Add('X1.BD', Rec, xRec);
    end;

    trigger OnDelete()
    begin
        XrmProc1(xRec);
    end;

    trigger OnAfterDelete()
    begin
        Log.Add('X1.AD', Rec, xRec);
    end;

    procedure XrmProc1(var xR: Record "LT XRM Two")
    var
        Helper: Codeunit "LT XRM Helper";
    begin
        if Log.GetMutate() = 'X1' then
            xR.FldA := 'MUT1';
        Helper.ReadTwo('X1.P', xR);
    end;
}

tableextension 55425 "LT XRM Two Ext 2" extends "LT XRM Two"
{
    var
        Log: Codeunit "LT XRM Log";

    trigger OnBeforeInsert()
    begin
        Log.Add('X2.BI', Rec, xRec);
    end;

    trigger OnInsert()
    begin
        XrmProc2(xRec);
    end;

    trigger OnAfterInsert()
    begin
        Log.Add('X2.AI', Rec, xRec);
    end;

    trigger OnBeforeDelete()
    begin
        Log.Add('X2.BD', Rec, xRec);
    end;

    trigger OnDelete()
    begin
        XrmProc2(xRec);
    end;

    trigger OnAfterDelete()
    begin
        Log.Add('X2.AD', Rec, xRec);
    end;

    procedure XrmProc2(var xR: Record "LT XRM Two")
    var
        Helper: Codeunit "LT XRM Helper";
    begin
        if Log.GetMutate() = 'X2' then
            xR.FldA := 'MUT2';
        Helper.ReadTwo('X2.P', xR);
    end;
}

table 55410 "LT XRM Many"
{
    DataClassification = CustomerContent;

    fields
    {
        field(1; K; Code[10]) { }
        field(2; FldA; Code[10]) { }
    }

    keys
    {
        key(PK; K) { Clustered = true; }
    }

    var
        Log: Codeunit "LT XRM Log";

    trigger OnInsert()
    begin
        Log.Add('T.I', Rec, xRec);
    end;

    trigger OnDelete()
    begin
        Log.Add('T.D', Rec, xRec);
    end;
}

tableextension 55411 "LT XRM Many Ext 1" extends "LT XRM Many"
{
    var
        Log: Codeunit "LT XRM Log";

    trigger OnBeforeInsert()
    begin
        Log.Add('X1.BI', Rec, xRec);
    end;

    trigger OnInsert()
    begin
        XrmProc1(xRec);
    end;

    trigger OnAfterInsert()
    begin
        Log.Add('X1.AI', Rec, xRec);
    end;

    trigger OnBeforeDelete()
    begin
        Log.Add('X1.BD', Rec, xRec);
    end;

    trigger OnDelete()
    begin
        XrmProc1(xRec);
    end;

    trigger OnAfterDelete()
    begin
        Log.Add('X1.AD', Rec, xRec);
    end;

    procedure XrmProc1(var xR: Record "LT XRM Many")
    var
        Helper: Codeunit "LT XRM Helper";
    begin
        if Log.GetMutate() = 'X1' then
            xR.FldA := 'MUT1';
        Helper.ReadMany('X1.P', xR);
    end;
}

tableextension 55412 "LT XRM Many Ext 2" extends "LT XRM Many"
{
    var
        Log: Codeunit "LT XRM Log";

    trigger OnBeforeInsert()
    begin
        Log.Add('X2.BI', Rec, xRec);
    end;

    trigger OnInsert()
    begin
        XrmProc2(xRec);
    end;

    trigger OnAfterInsert()
    begin
        Log.Add('X2.AI', Rec, xRec);
    end;

    trigger OnBeforeDelete()
    begin
        Log.Add('X2.BD', Rec, xRec);
    end;

    trigger OnDelete()
    begin
        XrmProc2(xRec);
    end;

    trigger OnAfterDelete()
    begin
        Log.Add('X2.AD', Rec, xRec);
    end;

    procedure XrmProc2(var xR: Record "LT XRM Many")
    var
        Helper: Codeunit "LT XRM Helper";
    begin
        if Log.GetMutate() = 'X2' then
            xR.FldA := 'MUT2';
        Helper.ReadMany('X2.P', xR);
    end;
}

tableextension 55413 "LT XRM Many Ext 3" extends "LT XRM Many"
{
    var
        Log: Codeunit "LT XRM Log";

    trigger OnBeforeInsert()
    begin
        Log.Add('X3.BI', Rec, xRec);
    end;

    trigger OnInsert()
    begin
        XrmProc3(xRec);
    end;

    trigger OnAfterInsert()
    begin
        Log.Add('X3.AI', Rec, xRec);
    end;

    trigger OnBeforeDelete()
    begin
        Log.Add('X3.BD', Rec, xRec);
    end;

    trigger OnDelete()
    begin
        XrmProc3(xRec);
    end;

    trigger OnAfterDelete()
    begin
        Log.Add('X3.AD', Rec, xRec);
    end;

    procedure XrmProc3(var xR: Record "LT XRM Many")
    var
        Helper: Codeunit "LT XRM Helper";
    begin
        if Log.GetMutate() = 'X3' then
            xR.FldA := 'MUT3';
        Helper.ReadMany('X3.P', xR);
    end;
}

tableextension 55414 "LT XRM Many Ext 4" extends "LT XRM Many"
{
    var
        Log: Codeunit "LT XRM Log";

    trigger OnBeforeInsert()
    begin
        Log.Add('X4.BI', Rec, xRec);
    end;

    trigger OnInsert()
    begin
        XrmProc4(xRec);
    end;

    trigger OnAfterInsert()
    begin
        Log.Add('X4.AI', Rec, xRec);
    end;

    trigger OnBeforeDelete()
    begin
        Log.Add('X4.BD', Rec, xRec);
    end;

    trigger OnDelete()
    begin
        XrmProc4(xRec);
    end;

    trigger OnAfterDelete()
    begin
        Log.Add('X4.AD', Rec, xRec);
    end;

    procedure XrmProc4(var xR: Record "LT XRM Many")
    var
        Helper: Codeunit "LT XRM Helper";
    begin
        if Log.GetMutate() = 'X4' then
            xR.FldA := 'MUT4';
        Helper.ReadMany('X4.P', xR);
    end;
}

tableextension 55415 "LT XRM Many Ext 5" extends "LT XRM Many"
{
    var
        Log: Codeunit "LT XRM Log";

    trigger OnBeforeInsert()
    begin
        Log.Add('X5.BI', Rec, xRec);
    end;

    trigger OnInsert()
    begin
        XrmProc5(xRec);
    end;

    trigger OnAfterInsert()
    begin
        Log.Add('X5.AI', Rec, xRec);
    end;

    trigger OnBeforeDelete()
    begin
        Log.Add('X5.BD', Rec, xRec);
    end;

    trigger OnDelete()
    begin
        XrmProc5(xRec);
    end;

    trigger OnAfterDelete()
    begin
        Log.Add('X5.AD', Rec, xRec);
    end;

    procedure XrmProc5(var xR: Record "LT XRM Many")
    var
        Helper: Codeunit "LT XRM Helper";
    begin
        if Log.GetMutate() = 'X5' then
            xR.FldA := 'MUT5';
        Helper.ReadMany('X5.P', xR);
    end;
}

tableextension 55416 "LT XRM Many Ext 6" extends "LT XRM Many"
{
    var
        Log: Codeunit "LT XRM Log";

    trigger OnBeforeInsert()
    begin
        Log.Add('X6.BI', Rec, xRec);
    end;

    trigger OnInsert()
    begin
        XrmProc6(xRec);
    end;

    trigger OnAfterInsert()
    begin
        Log.Add('X6.AI', Rec, xRec);
    end;

    trigger OnBeforeDelete()
    begin
        Log.Add('X6.BD', Rec, xRec);
    end;

    trigger OnDelete()
    begin
        XrmProc6(xRec);
    end;

    trigger OnAfterDelete()
    begin
        Log.Add('X6.AD', Rec, xRec);
    end;

    procedure XrmProc6(var xR: Record "LT XRM Many")
    var
        Helper: Codeunit "LT XRM Helper";
    begin
        if Log.GetMutate() = 'X6' then
            xR.FldA := 'MUT6';
        Helper.ReadMany('X6.P', xR);
    end;
}

tableextension 55417 "LT XRM Many Ext 7" extends "LT XRM Many"
{
    var
        Log: Codeunit "LT XRM Log";

    trigger OnBeforeInsert()
    begin
        Log.Add('X7.BI', Rec, xRec);
    end;

    trigger OnInsert()
    begin
        XrmProc7(xRec);
    end;

    trigger OnAfterInsert()
    begin
        Log.Add('X7.AI', Rec, xRec);
    end;

    trigger OnBeforeDelete()
    begin
        Log.Add('X7.BD', Rec, xRec);
    end;

    trigger OnDelete()
    begin
        XrmProc7(xRec);
    end;

    trigger OnAfterDelete()
    begin
        Log.Add('X7.AD', Rec, xRec);
    end;

    procedure XrmProc7(var xR: Record "LT XRM Many")
    var
        Helper: Codeunit "LT XRM Helper";
    begin
        if Log.GetMutate() = 'X7' then
            xR.FldA := 'MUT7';
        Helper.ReadMany('X7.P', xR);
    end;
}

tableextension 55418 "LT XRM Many Ext 8" extends "LT XRM Many"
{
    var
        Log: Codeunit "LT XRM Log";

    trigger OnBeforeInsert()
    begin
        Log.Add('X8.BI', Rec, xRec);
    end;

    trigger OnInsert()
    begin
        XrmProc8(xRec);
    end;

    trigger OnAfterInsert()
    begin
        Log.Add('X8.AI', Rec, xRec);
    end;

    trigger OnBeforeDelete()
    begin
        Log.Add('X8.BD', Rec, xRec);
    end;

    trigger OnDelete()
    begin
        XrmProc8(xRec);
    end;

    trigger OnAfterDelete()
    begin
        Log.Add('X8.AD', Rec, xRec);
    end;

    procedure XrmProc8(var xR: Record "LT XRM Many")
    var
        Helper: Codeunit "LT XRM Helper";
    begin
        if Log.GetMutate() = 'X8' then
            xR.FldA := 'MUT8';
        Helper.ReadMany('X8.P', xR);
    end;
}

tableextension 55419 "LT XRM Many Ext 9" extends "LT XRM Many"
{
    var
        Log: Codeunit "LT XRM Log";

    trigger OnBeforeInsert()
    begin
        Log.Add('X9.BI', Rec, xRec);
    end;

    trigger OnInsert()
    begin
        XrmProc9(xRec);
    end;

    trigger OnAfterInsert()
    begin
        Log.Add('X9.AI', Rec, xRec);
    end;

    trigger OnBeforeDelete()
    begin
        Log.Add('X9.BD', Rec, xRec);
    end;

    trigger OnDelete()
    begin
        XrmProc9(xRec);
    end;

    trigger OnAfterDelete()
    begin
        Log.Add('X9.AD', Rec, xRec);
    end;

    procedure XrmProc9(var xR: Record "LT XRM Many")
    var
        Helper: Codeunit "LT XRM Helper";
    begin
        if Log.GetMutate() = 'X9' then
            xR.FldA := 'MUT9';
        Helper.ReadMany('X9.P', xR);
    end;
}

tableextension 55420 "LT XRM Many Ext 10" extends "LT XRM Many"
{
    var
        Log: Codeunit "LT XRM Log";

    trigger OnBeforeInsert()
    begin
        Log.Add('X10.BI', Rec, xRec);
    end;

    trigger OnInsert()
    begin
        XrmProc10(xRec);
    end;

    trigger OnAfterInsert()
    begin
        Log.Add('X10.AI', Rec, xRec);
    end;

    trigger OnBeforeDelete()
    begin
        Log.Add('X10.BD', Rec, xRec);
    end;

    trigger OnDelete()
    begin
        XrmProc10(xRec);
    end;

    trigger OnAfterDelete()
    begin
        Log.Add('X10.AD', Rec, xRec);
    end;

    procedure XrmProc10(var xR: Record "LT XRM Many")
    var
        Helper: Codeunit "LT XRM Helper";
    begin
        if Log.GetMutate() = 'X10' then
            xR.FldA := 'MUT10';
        Helper.ReadMany('X10.P', xR);
    end;
}

tableextension 55421 "LT XRM Many Ext 11" extends "LT XRM Many"
{
    var
        Log: Codeunit "LT XRM Log";

    trigger OnBeforeInsert()
    begin
        Log.Add('X11.BI', Rec, xRec);
    end;

    trigger OnInsert()
    begin
        XrmProc11(xRec);
    end;

    trigger OnAfterInsert()
    begin
        Log.Add('X11.AI', Rec, xRec);
    end;

    trigger OnBeforeDelete()
    begin
        Log.Add('X11.BD', Rec, xRec);
    end;

    trigger OnDelete()
    begin
        XrmProc11(xRec);
    end;

    trigger OnAfterDelete()
    begin
        Log.Add('X11.AD', Rec, xRec);
    end;

    procedure XrmProc11(var xR: Record "LT XRM Many")
    var
        Helper: Codeunit "LT XRM Helper";
    begin
        if Log.GetMutate() = 'X11' then
            xR.FldA := 'MUT11';
        Helper.ReadMany('X11.P', xR);
    end;
}

tableextension 55422 "LT XRM Many Ext 12" extends "LT XRM Many"
{
    var
        Log: Codeunit "LT XRM Log";

    trigger OnBeforeInsert()
    begin
        Log.Add('X12.BI', Rec, xRec);
    end;

    trigger OnInsert()
    begin
        XrmProc12(xRec);
    end;

    trigger OnAfterInsert()
    begin
        Log.Add('X12.AI', Rec, xRec);
    end;

    trigger OnBeforeDelete()
    begin
        Log.Add('X12.BD', Rec, xRec);
    end;

    trigger OnDelete()
    begin
        XrmProc12(xRec);
    end;

    trigger OnAfterDelete()
    begin
        Log.Add('X12.AD', Rec, xRec);
    end;

    procedure XrmProc12(var xR: Record "LT XRM Many")
    var
        Helper: Codeunit "LT XRM Helper";
    begin
        if Log.GetMutate() = 'X12' then
            xR.FldA := 'MUT12';
        Helper.ReadMany('X12.P', xR);
    end;
}

table 55430 "LT XRM Names"
{
    DataClassification = CustomerContent;

    fields
    {
        field(1; K; Code[10]) { }
        field(2; A; Code[10])
        {
            trigger OnValidate()
            begin
                Log.AddText('N.VA');
            end;
        }
        field(3; AB; Code[10])
        {
            trigger OnValidate()
            begin
                Log.AddText('N.VAB');
            end;
        }
        field(4; B; Code[10]) { }
    }

    keys
    {
        key(PK; K) { Clustered = true; }
    }

    var
        Log: Codeunit "LT XRM Log";
}

codeunit 55431 "LT XRM Name Subs"
{
    EventSubscriberInstance = Manual;

    var
        Log: Codeunit "LT XRM Log";

    [EventSubscriber(ObjectType::Table, Database::"LT XRM Names", 'OnBeforeValidateEvent', 'A', false, false)]
    local procedure BeforeA(var Rec: Record "LT XRM Names")
    begin
        Log.AddText('S.BVA');
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT XRM Names", 'OnAfterValidateEvent', 'A', false, false)]
    local procedure AfterA(var Rec: Record "LT XRM Names")
    begin
        Log.AddText('S.AVA');
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT XRM Names", 'OnBeforeValidateEvent', 'AB', false, false)]
    local procedure BeforeAB(var Rec: Record "LT XRM Names")
    begin
        Log.AddText('S.BVAB');
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT XRM Names", 'OnAfterValidateEvent', 'AB', false, false)]
    local procedure AfterAB(var Rec: Record "LT XRM Names")
    begin
        Log.AddText('S.AVAB');
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT XRM Names", 'OnBeforeValidateEvent', 'B', false, false)]
    local procedure BeforeB(var Rec: Record "LT XRM Names")
    begin
        Log.AddText('S.BVB1');
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT XRM Names", 'OnAfterValidateEvent', 'B', false, false)]
    local procedure AfterB(var Rec: Record "LT XRM Names")
    begin
        Log.AddText('S.AVB1');
    end;
}

codeunit 55400 "LT XRM Log"
{
    SingleInstance = true;

    var
        Lines: List of [Text];
        Mutate: Text;
        Active: Boolean;

    procedure Reset()
    begin
        Clear(Lines);
        Mutate := '';
    end;

    // The extensions of Customer, Contact and Sales Line log only while a test of this probe runs: Start() of the test
    // codeunit turns the log on, Flush() turns it off, so the other tests of the app do not run the logging code.
    procedure Enable()
    begin
        Active := true;
    end;

    procedure Disable()
    begin
        Active := false;
    end;

    procedure IsOn(): Boolean
    begin
        exit(Active);
    end;

    procedure SetMutate(Site: Text)
    begin
        Mutate := Site;
    end;

    procedure GetMutate(): Text
    begin
        exit(Mutate);
    end;

    procedure Add(Site: Text; R: Variant; X: Variant)
    begin
        Lines.Add(Site + ' r=' + Fmt(R) + ' x=' + Fmt(X));
    end;

    procedure AddX(Site: Text; X: Variant)
    begin
        Lines.Add(Site + ' x=' + Fmt(X));
    end;

    procedure AddText(Value: Text)
    begin
        Lines.Add(Value);
    end;

    procedure Count(): Integer
    begin
        exit(Lines.Count());
    end;

    procedure Line(Index: Integer): Text
    begin
        exit(Lines.Get(Index));
    end;

    local procedure Fmt(V: Variant): Text
    var
        RecRef: RecordRef;
    begin
        RecRef.GetTable(V);
        case RecRef.Number of
            Database::Customer:
                exit(Fields(RecRef, '1,2,5,6,L,55400'));
            Database::Vendor, Database::Contact:
                exit(Fields(RecRef, '1,2,5,6,L'));
            Database::"Sales Line":
                exit(Fields(RecRef, '1,3,4,5,6,11,15,55400'));
            Database::"LT XRM Row":
                exit(Fields(RecRef, '1,2,3,4,55400'));
        end;
        exit(Fields(RecRef, '1,2'));
    end;

    local procedure Fields(RecRef: RecordRef; List: Text) Result: Text
    var
        FieldRef: FieldRef;
        Part: Text;
        FieldNo: Integer;
    begin
        foreach Part in List.Split(',') do begin
            if Result <> '' then
                Result += '/';
            if Part = 'L' then begin
                FieldRef := RecRef.Field(54);
                if Format(FieldRef.Value) = '' then
                    Result += 'L0'
                else
                    Result += 'L1';
            end else begin
                Evaluate(FieldNo, Part);
                FieldRef := RecRef.Field(FieldNo);
                Result += Format(FieldRef.Value);
            end;
        end;
    end;
}

codeunit 55404 "LT XRM Helper"
{
    var
        Log: Codeunit "LT XRM Log";

    procedure RowByVar(Site: Text; var R: Record "LT XRM Row"; var X: Record "LT XRM Row")
    begin
        Log.Add(Site, R, X);
        if Log.GetMutate() = Site then
            X.FldC := 'MUT';
    end;

    procedure RowByVal(Site: Text; R: Record "LT XRM Row"; X: Record "LT XRM Row")
    begin
        Log.Add(Site, R, X);
    end;

    procedure ReadSalesLine(Site: Text; xSalesLine: Record "Sales Line")
    begin
        Log.AddX(Site, xSalesLine);
    end;

    procedure ReadOne(Site: Text; xR: Record "LT XRM One")
    begin
        Log.AddX(Site, xR);
    end;

    procedure ReadTwo(Site: Text; xR: Record "LT XRM Two")
    begin
        Log.AddX(Site, xR);
    end;

    procedure ReadMany(Site: Text; xR: Record "LT XRM Many")
    begin
        Log.AddX(Site, xR);
    end;
}

codeunit 55407 "LT XRM Lib"
{
    procedure CreateSalesLine(var SalesLine: Record "Sales Line")
    begin
        SalesLine.Init();
        SalesLine.Validate("Document Type", SalesLine."Document Type"::Order);
        SalesLine.Validate("Document No.", 'XRM1');
        SalesLine."Line No." := 20000;
        SalesLine.Description := 'LIB';
        SalesLine.Insert(true);
    end;

    procedure DeleteSalesLine(var SalesLine: Record "Sales Line")
    begin
        SalesLine.Delete(true);
    end;

    procedure CreateOne(var R: Record "LT XRM One")
    begin
        R.Init();
        R.K := 'K2';
        R.FldA := 'LIB';
        R.Insert(true);
    end;

    procedure DeleteOne(var R: Record "LT XRM One")
    begin
        R.Delete(true);
    end;

    procedure CreateTwo(var R: Record "LT XRM Two")
    begin
        R.Init();
        R.K := 'K2';
        R.FldA := 'LIB';
        R.Insert(true);
    end;

    procedure DeleteTwo(var R: Record "LT XRM Two")
    begin
        R.Delete(true);
    end;

    procedure CreateMany(var R: Record "LT XRM Many")
    begin
        R.Init();
        R.K := 'K2';
        R.FldA := 'LIB';
        R.Insert(true);
    end;

    procedure DeleteMany(var R: Record "LT XRM Many")
    begin
        R.Delete(true);
    end;
}

codeunit 55408 "LT XRM SL Insert"
{
    TableNo = "Sales Line";

    trigger OnRun()
    begin
        Rec.Insert(true);
    end;
}

codeunit 55409 "LT XRM SL Delete"
{
    TableNo = "Sales Line";

    trigger OnRun()
    begin
        Rec.Delete(true);
    end;
}

codeunit 55403 "LT XRM Subs"
{
    EventSubscriberInstance = Manual;

    var
        Log: Codeunit "LT XRM Log";

    [EventSubscriber(ObjectType::Table, Database::"LT XRM Row", 'OnBeforeModifyEvent', '', false, false)]
    local procedure RowBeforeModify(var Rec: Record "LT XRM Row"; var xRec: Record "LT XRM Row"; RunTrigger: Boolean)
    begin
        Log.Add('S.BM ' + Format(RunTrigger), Rec, xRec);
        if Log.GetMutate() = 'S.BM' then
            xRec.FldC := 'MUT';
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT XRM Row", 'OnAfterModifyEvent', '', false, false)]
    local procedure RowAfterModify(var Rec: Record "LT XRM Row"; var xRec: Record "LT XRM Row"; RunTrigger: Boolean)
    begin
        Log.Add('S.AM ' + Format(RunTrigger), Rec, xRec);
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT XRM Row", 'OnBeforeRenameEvent', '', false, false)]
    local procedure RowBeforeRename(var Rec: Record "LT XRM Row"; var xRec: Record "LT XRM Row"; RunTrigger: Boolean)
    begin
        Log.Add('S.BR ' + Format(RunTrigger), Rec, xRec);
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT XRM Row", 'OnAfterRenameEvent', '', false, false)]
    local procedure RowAfterRename(var Rec: Record "LT XRM Row"; var xRec: Record "LT XRM Row"; RunTrigger: Boolean)
    begin
        Log.Add('S.AR ' + Format(RunTrigger), Rec, xRec);
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT XRM Row", 'OnBeforeValidateEvent', 'FldA', false, false)]
    local procedure RowBeforeValidate(var Rec: Record "LT XRM Row"; var xRec: Record "LT XRM Row"; CurrFieldNo: Integer)
    begin
        Log.Add('S.BV', Rec, xRec);
        if Log.GetMutate() = 'S.BV' then
            xRec.FldC := 'MUT';
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT XRM Row", 'OnAfterValidateEvent', 'FldA', false, false)]
    local procedure RowAfterValidate(var Rec: Record "LT XRM Row"; var xRec: Record "LT XRM Row"; CurrFieldNo: Integer)
    begin
        Log.Add('S.AV', Rec, xRec);
    end;

    [EventSubscriber(ObjectType::Table, Database::Customer, 'OnBeforeModifyEvent', '', false, false)]
    local procedure CustBeforeModify(var Rec: Record Customer; var xRec: Record Customer; RunTrigger: Boolean)
    begin
        if CopyStr(Rec."No.", 1, 3) <> 'XRM' then
            exit;
        Log.Add('S.BM ' + Format(RunTrigger), Rec, xRec);
        if Log.GetMutate() = 'S.BM' then
            xRec."Address 2" := 'MUT';
    end;

    [EventSubscriber(ObjectType::Table, Database::Customer, 'OnAfterModifyEvent', '', false, false)]
    local procedure CustAfterModify(var Rec: Record Customer; var xRec: Record Customer; RunTrigger: Boolean)
    begin
        if CopyStr(Rec."No.", 1, 3) <> 'XRM' then
            exit;
        Log.Add('S.AM ' + Format(RunTrigger), Rec, xRec);
    end;

    [EventSubscriber(ObjectType::Table, Database::Customer, 'OnBeforeRenameEvent', '', false, false)]
    local procedure CustBeforeRename(var Rec: Record Customer; var xRec: Record Customer; RunTrigger: Boolean)
    begin
        if CopyStr(Rec."No.", 1, 3) <> 'XRM' then
            exit;
        Log.Add('S.BR ' + Format(RunTrigger), Rec, xRec);
    end;

    [EventSubscriber(ObjectType::Table, Database::Customer, 'OnAfterRenameEvent', '', false, false)]
    local procedure CustAfterRename(var Rec: Record Customer; var xRec: Record Customer; RunTrigger: Boolean)
    begin
        if CopyStr(Rec."No.", 1, 3) <> 'XRM' then
            exit;
        Log.Add('S.AR ' + Format(RunTrigger), Rec, xRec);
    end;

    [EventSubscriber(ObjectType::Table, Database::Customer, 'OnBeforeValidateEvent', 'Name', false, false)]
    local procedure CustBeforeValidate(var Rec: Record Customer; var xRec: Record Customer; CurrFieldNo: Integer)
    begin
        if CopyStr(Rec."No.", 1, 3) <> 'XRM' then
            exit;
        Log.Add('S.BV', Rec, xRec);
        if Log.GetMutate() = 'S.BV' then
            xRec."Address 2" := 'MUT';
    end;

    [EventSubscriber(ObjectType::Table, Database::Customer, 'OnAfterValidateEvent', 'Name', false, false)]
    local procedure CustAfterValidate(var Rec: Record Customer; var xRec: Record Customer; CurrFieldNo: Integer)
    begin
        if CopyStr(Rec."No.", 1, 3) <> 'XRM' then
            exit;
        Log.Add('S.AV', Rec, xRec);
    end;

    [EventSubscriber(ObjectType::Table, Database::Vendor, 'OnBeforeModifyEvent', '', false, false)]
    local procedure VendBeforeModify(var Rec: Record Vendor; var xRec: Record Vendor; RunTrigger: Boolean)
    begin
        if CopyStr(Rec."No.", 1, 3) <> 'XRM' then
            exit;
        Log.Add('S.BM ' + Format(RunTrigger), Rec, xRec);
        if Log.GetMutate() = 'S.BM' then
            xRec."Address 2" := 'MUT';
    end;

    [EventSubscriber(ObjectType::Table, Database::Vendor, 'OnAfterModifyEvent', '', false, false)]
    local procedure VendAfterModify(var Rec: Record Vendor; var xRec: Record Vendor; RunTrigger: Boolean)
    begin
        if CopyStr(Rec."No.", 1, 3) <> 'XRM' then
            exit;
        Log.Add('S.AM ' + Format(RunTrigger), Rec, xRec);
    end;

    [EventSubscriber(ObjectType::Table, Database::Vendor, 'OnBeforeRenameEvent', '', false, false)]
    local procedure VendBeforeRename(var Rec: Record Vendor; var xRec: Record Vendor; RunTrigger: Boolean)
    begin
        if CopyStr(Rec."No.", 1, 3) <> 'XRM' then
            exit;
        Log.Add('S.BR ' + Format(RunTrigger), Rec, xRec);
    end;

    [EventSubscriber(ObjectType::Table, Database::Vendor, 'OnAfterRenameEvent', '', false, false)]
    local procedure VendAfterRename(var Rec: Record Vendor; var xRec: Record Vendor; RunTrigger: Boolean)
    begin
        if CopyStr(Rec."No.", 1, 3) <> 'XRM' then
            exit;
        Log.Add('S.AR ' + Format(RunTrigger), Rec, xRec);
    end;

    [EventSubscriber(ObjectType::Table, Database::Vendor, 'OnBeforeValidateEvent', 'Name', false, false)]
    local procedure VendBeforeValidate(var Rec: Record Vendor; var xRec: Record Vendor; CurrFieldNo: Integer)
    begin
        if CopyStr(Rec."No.", 1, 3) <> 'XRM' then
            exit;
        Log.Add('S.BV', Rec, xRec);
        if Log.GetMutate() = 'S.BV' then
            xRec."Address 2" := 'MUT';
    end;

    [EventSubscriber(ObjectType::Table, Database::Vendor, 'OnAfterValidateEvent', 'Name', false, false)]
    local procedure VendAfterValidate(var Rec: Record Vendor; var xRec: Record Vendor; CurrFieldNo: Integer)
    begin
        if CopyStr(Rec."No.", 1, 3) <> 'XRM' then
            exit;
        Log.Add('S.AV', Rec, xRec);
    end;

    [EventSubscriber(ObjectType::Table, Database::Contact, 'OnBeforeModifyEvent', '', false, false)]
    local procedure ContBeforeModify(var Rec: Record Contact; var xRec: Record Contact; RunTrigger: Boolean)
    begin
        if CopyStr(Rec."No.", 1, 3) <> 'XRM' then
            exit;
        Log.Add('S.BM ' + Format(RunTrigger), Rec, xRec);
        if Log.GetMutate() = 'S.BM' then
            xRec."Address 2" := 'MUT';
    end;

    [EventSubscriber(ObjectType::Table, Database::Contact, 'OnAfterModifyEvent', '', false, false)]
    local procedure ContAfterModify(var Rec: Record Contact; var xRec: Record Contact; RunTrigger: Boolean)
    begin
        if CopyStr(Rec."No.", 1, 3) <> 'XRM' then
            exit;
        Log.Add('S.AM ' + Format(RunTrigger), Rec, xRec);
    end;

    [EventSubscriber(ObjectType::Table, Database::Contact, 'OnBeforeRenameEvent', '', false, false)]
    local procedure ContBeforeRename(var Rec: Record Contact; var xRec: Record Contact; RunTrigger: Boolean)
    begin
        if CopyStr(Rec."No.", 1, 3) <> 'XRM' then
            exit;
        Log.Add('S.BR ' + Format(RunTrigger), Rec, xRec);
    end;

    [EventSubscriber(ObjectType::Table, Database::Contact, 'OnAfterRenameEvent', '', false, false)]
    local procedure ContAfterRename(var Rec: Record Contact; var xRec: Record Contact; RunTrigger: Boolean)
    begin
        if CopyStr(Rec."No.", 1, 3) <> 'XRM' then
            exit;
        Log.Add('S.AR ' + Format(RunTrigger), Rec, xRec);
    end;

    [EventSubscriber(ObjectType::Table, Database::Contact, 'OnBeforeValidateEvent', 'Name', false, false)]
    local procedure ContBeforeValidate(var Rec: Record Contact; var xRec: Record Contact; CurrFieldNo: Integer)
    begin
        if CopyStr(Rec."No.", 1, 3) <> 'XRM' then
            exit;
        Log.Add('S.BV', Rec, xRec);
        if Log.GetMutate() = 'S.BV' then
            xRec."Address 2" := 'MUT';
    end;

    [EventSubscriber(ObjectType::Table, Database::Contact, 'OnAfterValidateEvent', 'Name', false, false)]
    local procedure ContAfterValidate(var Rec: Record Contact; var xRec: Record Contact; CurrFieldNo: Integer)
    begin
        if CopyStr(Rec."No.", 1, 3) <> 'XRM' then
            exit;
        Log.Add('S.AV', Rec, xRec);
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT XRM Row", 'OnBeforeValidateEvent', 'FldB', false, false)]
    local procedure RowBeforeValidateFldB(var Rec: Record "LT XRM Row"; var xRec: Record "LT XRM Row"; CurrFieldNo: Integer)
    begin
        Log.Add('S.BVB', Rec, xRec);
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT XRM Row", 'OnAfterValidateEvent', 'FldB', false, false)]
    local procedure RowAfterValidateFldB(var Rec: Record "LT XRM Row"; var xRec: Record "LT XRM Row"; CurrFieldNo: Integer)
    begin
        Log.Add('S.AVB', Rec, xRec);
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT XRM Row", 'OnBeforeValidateEvent', 'FldC', false, false)]
    local procedure RowBeforeValidateFldC(var Rec: Record "LT XRM Row"; var xRec: Record "LT XRM Row"; CurrFieldNo: Integer)
    begin
        Log.Add('S.BVC', Rec, xRec);
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT XRM Row", 'OnAfterValidateEvent', 'FldC', false, false)]
    local procedure RowAfterValidateFldC(var Rec: Record "LT XRM Row"; var xRec: Record "LT XRM Row"; CurrFieldNo: Integer)
    begin
        Log.Add('S.AVC', Rec, xRec);
    end;
}
