// Probe (al-runner issue 11500): the request page matrix, what a request page without a row shows.
// Scope: in-scope
// Fixtures used: SH Trace (codeunit 53001); own objects 94340 - 94375
// BC versions: 27, 28, 29

table 94340 "LT RQM Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; PK; Code[10]) { DataClassification = SystemMetadata; }
        field(2; N3; Text[30]) { DataClassification = SystemMetadata; }
        field(3; NFG; Text[30]) { DataClassification = SystemMetadata; }
        field(4; NFR; Text[30]) { DataClassification = SystemMetadata; }
        field(5; E3; Text[30]) { DataClassification = SystemMetadata; }
        field(6; EFG; Text[30]) { DataClassification = SystemMetadata; }
        field(7; EFR; Text[30]) { DataClassification = SystemMetadata; }
        field(8; P1; Boolean) { DataClassification = SystemMetadata; }
        field(9; P2; Boolean) { DataClassification = SystemMetadata; }
        field(10; P3; Boolean) { DataClassification = SystemMetadata; }
        field(11; Q1; Boolean) { DataClassification = SystemMetadata; }
        field(12; S1; Boolean) { DataClassification = SystemMetadata; }
        field(13; V1; Boolean) { DataClassification = SystemMetadata; }
        field(14; V2; Boolean) { DataClassification = SystemMetadata; }
        field(15; V3; Boolean) { DataClassification = SystemMetadata; }
    }

    keys
    {
        key(PK; PK) { }
    }
}

table 94341 "LT RQM Stored Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; PK; Code[10]) { DataClassification = SystemMetadata; }
        field(2; N3; Text[30]) { DataClassification = SystemMetadata; }
    }

    keys
    {
        key(PK; PK) { }
    }
}

report 94342 "LT RQM Empty"
{
    ProcessingOnly = true;

    requestpage
    {
        SourceTable = "LT RQM Row";
        SourceTableTemporary = true;

        layout
        {
            area(Content)
            {
                field(CTx; Tx)
                {
                    ApplicationArea = All;
                }
                field(COth; Oth)
                {
                    ApplicationArea = All;
                }
                field(CI; I)
                {
                    ApplicationArea = All;
                    trigger OnValidate()
                    begin
                        if I = 13 then begin
                            Oth := 'half';
                            Error('no13');
                        end;
                    end;
                }
                field(CB; B)
                {
                    ApplicationArea = All;
                }
                field(CDa; Da)
                {
                    ApplicationArea = All;
                }
                field(CDc; Dc)
                {
                    ApplicationArea = All;
                }
                field(CTm; Tm)
                {
                    ApplicationArea = All;
                }
                field(CExpr; I + 1)
                {
                    ApplicationArea = All;
                }
                field(CCat; Tx + '!')
                {
                    ApplicationArea = All;
                }
                field(CRw; Rw.N3)
                {
                    ApplicationArea = All;
                }
                field(CRec; Rec.N3)
                {
                    ApplicationArea = All;
                }
                field(CSrc; Src())
                {
                    ApplicationArea = All;
                }
                field(CEn; Tx)
                {
                    ApplicationArea = All;
                    Enabled = B;
                }
                field(CDis; Tx)
                {
                    ApplicationArea = All;
                    Enabled = not B;
                }
                field(CEd; Tx)
                {
                    ApplicationArea = All;
                    Editable = B;
                }
                field(CVis; Tx)
                {
                    ApplicationArea = All;
                    Visible = B;
                }
                field(CHid; Tx)
                {
                    ApplicationArea = All;
                    Visible = not B;
                }
                field(CLk; Lk)
                {
                    ApplicationArea = All;
                    trigger OnLookup(var Text: Text): Boolean
                    begin
                        Text := 'lk';
                        exit(true);
                    end;
                }
                field(CLkF; Lk)
                {
                    ApplicationArea = All;
                    trigger OnLookup(var Text: Text): Boolean
                    begin
                        Oth := 'lkf';
                        exit(false);
                    end;
                }
                field(CAs; Lk)
                {
                    ApplicationArea = All;
                    trigger OnAssistEdit()
                    begin
                        Oth := 'as';
                    end;
                }
                field(CDd; Lk)
                {
                    ApplicationArea = All;
                    trigger OnDrillDown()
                    begin
                        Oth := 'dd';
                    end;
                }
                field(CRo; Ro)
                {
                    ApplicationArea = All;
                    Editable = false;
                }
                field(CG; G)
                {
                    ApplicationArea = All;
                }
                field(CRejDel; Ro)
                {
                    ApplicationArea = All;
                    trigger OnValidate()
                    begin
                        Rec.DeleteAll();
                        Error('gone');
                    end;
                }
                field(CRejFil; Ro)
                {
                    ApplicationArea = All;
                    trigger OnValidate()
                    begin
                        Rec.SetRange(PK, 'none');
                        Error('gone');
                    end;
                }
                field(CRejIns; Ro)
                {
                    ApplicationArea = All;
                    trigger OnValidate()
                    begin
                        Rec.Init();
                        Rec.PK := 'Z';
                        Rec.N3 := 'z0';
                        Rec.Insert();
                        Error('gone');
                    end;
                }
            }
        }
        actions
        {
            area(Processing)
            {
                action(ANone)
                {
                    ApplicationArea = All;
                    trigger OnAction()
                    var
                        Trace: Codeunit "SH Trace";
                    begin
                        Trace.Add('none');
                    end;
                }
            }
        }

        var
            Tx: Text;
            Oth: Text;
            I: Integer;
            B: Boolean;
            Da: Date;
            Dc: Decimal;
            Tm: Time;
            Rw: Record "LT RQM Row";
            Lk: Text;
            Ro: Text;

        trigger OnOpenPage()
        begin
            Tx := 'o0';
            Oth := 'p0';
            I := 5;
            B := true;
            Da := 20260105D;
            Dc := 1.5;
            Tm := 123000T;
            Rw.N3 := 'rw1';
            Lk := 'l0';
            Ro := 'r0';
        end;

        trigger OnQueryClosePage(CloseAction: Action): Boolean
        var
            Trace: Codeunit "SH Trace";
        begin
            Trace.Add('query tx=' + Tx + ' oth=' + Oth + ' i=' + Format(I) + ' rw=' + Rw.N3 + ' g=' + G + ' ro=' + Ro + ' rows=' + Format(Rec.Count()));
            exit(true);
        end;

        local procedure Src(): Text
        var
            Trace: Codeunit "SH Trace";
        begin
            Trace.Add('SRC');
            exit('s');
        end;
    }

    trigger OnInitReport()
    begin
        G := 'g0';
    end;

    var
        G: Text;
}

report 94343 "LT RQM Boom"
{
    ProcessingOnly = true;

    requestpage
    {
        SourceTable = "LT RQM Row";
        SourceTableTemporary = true;

        layout
        {
            area(Content)
            {
                field(CTx; Tx)
                {
                    ApplicationArea = All;
                }
                field(CBoom; Boom())
                {
                    ApplicationArea = All;
                }
                field(CSrc; Src())
                {
                    ApplicationArea = All;
                }
            }
        }

        var
            Tx: Text;

        trigger OnOpenPage()
        begin
            Tx := 'o0';
        end;

        local procedure Boom(): Text
        var
            Trace: Codeunit "SH Trace";
        begin
            Trace.Add('BOOM');
            Error('boom');
        end;

        local procedure Src(): Text
        var
            Trace: Codeunit "SH Trace";
        begin
            Trace.Add('SRC');
            exit('s');
        end;
    }
}

report 94344 "LT RQM Boom Row"
{
    ProcessingOnly = true;

    requestpage
    {
        SourceTable = "LT RQM Row";
        SourceTableTemporary = true;

        layout
        {
            area(Content)
            {
                field(CTx; Tx)
                {
                    ApplicationArea = All;
                }
                field(CBoom; Boom())
                {
                    ApplicationArea = All;
                }
                field(CSrc; Src())
                {
                    ApplicationArea = All;
                }
            }
        }

        var
            Tx: Text;

        trigger OnOpenPage()
        begin
            Rec.Init();
            Rec.PK := 'A';
            Rec.N3 := 'n0';
            Rec.Insert();
            Tx := 'o0';
        end;

        local procedure Boom(): Text
        var
            Trace: Codeunit "SH Trace";
        begin
            Trace.Add('BOOM');
            Error('boom');
        end;

        local procedure Src(): Text
        var
            Trace: Codeunit "SH Trace";
        begin
            Trace.Add('SRC');
            exit('s');
        end;
    }
}

report 94345 "LT RQM Layout"
{
    requestpage
    {
        SourceTable = "LT RQM Row";
        SourceTableTemporary = true;

        layout
        {
            area(Content)
            {
                field(CTx; Tx)
                {
                    ApplicationArea = All;
                }
                field(CI; I)
                {
                    ApplicationArea = All;
                }
                field(CExpr; I + 1)
                {
                    ApplicationArea = All;
                }
            }
        }

        var
            Tx: Text;
            I: Integer;

        trigger OnOpenPage()
        begin
            Tx := 'o0';
            I := 5;
        end;

        trigger OnQueryClosePage(CloseAction: Action): Boolean
        var
            Trace: Codeunit "SH Trace";
        begin
            Trace.Add('query tx=' + Tx);
            exit(true);
        end;
    }
}

report 94346 "LT RQM Rows"
{
    ProcessingOnly = true;

    requestpage
    {
        SourceTable = "LT RQM Row";
        SourceTableTemporary = true;

        layout
        {
            area(Content)
            {
                field(CTx; Tx)
                {
                    ApplicationArea = All;
                }
                field(COth; Oth)
                {
                    ApplicationArea = All;
                }
                field(CI; I)
                {
                    ApplicationArea = All;
                    trigger OnValidate()
                    begin
                        if I = 13 then begin
                            Oth := 'half';
                            Error('no13');
                        end;
                    end;
                }
                field(CB; B)
                {
                    ApplicationArea = All;
                }
                field(CDa; Da)
                {
                    ApplicationArea = All;
                }
                field(CDc; Dc)
                {
                    ApplicationArea = All;
                }
                field(CTm; Tm)
                {
                    ApplicationArea = All;
                }
                field(CExpr; I + 1)
                {
                    ApplicationArea = All;
                }
                field(CCat; Tx + '!')
                {
                    ApplicationArea = All;
                }
                field(CRw; Rw.N3)
                {
                    ApplicationArea = All;
                }
                field(CRec; Rec.N3)
                {
                    ApplicationArea = All;
                }
                field(CSrc; Src())
                {
                    ApplicationArea = All;
                }
                field(CEn; Tx)
                {
                    ApplicationArea = All;
                    Enabled = B;
                }
                field(CDis; Tx)
                {
                    ApplicationArea = All;
                    Enabled = not B;
                }
                field(CEd; Tx)
                {
                    ApplicationArea = All;
                    Editable = B;
                }
                field(CVis; Tx)
                {
                    ApplicationArea = All;
                    Visible = B;
                }
                field(CHid; Tx)
                {
                    ApplicationArea = All;
                    Visible = not B;
                }
                field(CDel; Lk)
                {
                    ApplicationArea = All;
                    trigger OnAssistEdit()
                    begin
                        Rec.DeleteAll();
                    end;
                }
                field(CDelU; Lk)
                {
                    ApplicationArea = All;
                    trigger OnAssistEdit()
                    begin
                        Rec.DeleteAll();
                        RequestOptionsPage.Update(false);
                    end;
                }
                field(CFil; Lk)
                {
                    ApplicationArea = All;
                    trigger OnAssistEdit()
                    begin
                        Rec.SetRange(PK, 'none');
                    end;
                }
                field(CFilU; Lk)
                {
                    ApplicationArea = All;
                    trigger OnAssistEdit()
                    begin
                        Rec.SetRange(PK, 'none');
                        RequestOptionsPage.Update(false);
                    end;
                }
                field(CRejDel; Ro)
                {
                    ApplicationArea = All;
                    trigger OnValidate()
                    begin
                        Rec.DeleteAll();
                        Error('gone');
                    end;
                }
                field(CRejFil; Ro)
                {
                    ApplicationArea = All;
                    trigger OnValidate()
                    begin
                        Rec.SetRange(PK, 'none');
                        Error('gone');
                    end;
                }
                field(CRejIns; Ro)
                {
                    ApplicationArea = All;
                    trigger OnValidate()
                    begin
                        Rec.Init();
                        Rec.PK := 'Z';
                        Rec.N3 := 'z0';
                        Rec.Insert();
                        Error('gone');
                    end;
                }
            }
        }

        var
            Tx: Text;
            Oth: Text;
            I: Integer;
            B: Boolean;
            Da: Date;
            Dc: Decimal;
            Tm: Time;
            Rw: Record "LT RQM Row";
            Lk: Text;
            Ro: Text;

        trigger OnOpenPage()
        begin
            Rec.Init();
            Rec.PK := 'A';
            Rec.N3 := 'n0';
            Rec.Insert();
            Tx := 'o0';
            Oth := 'p0';
            I := 5;
            B := true;
            Da := 20260105D;
            Dc := 1.5;
            Tm := 123000T;
            Rw.N3 := 'rw1';
            Lk := 'l0';
            Ro := 'r0';
        end;

        trigger OnQueryClosePage(CloseAction: Action): Boolean
        var
            Trace: Codeunit "SH Trace";
        begin
            Trace.Add('query tx=' + Tx + ' oth=' + Oth + ' i=' + Format(I) + ' rw=' + Rw.N3 + ' g=' + G + ' ro=' + Ro + ' rows=' + Format(Rec.Count()));
            exit(true);
        end;

        local procedure Src(): Text
        var
            Trace: Codeunit "SH Trace";
        begin
            Trace.Add('SRC');
            exit('s');
        end;
    }

    trigger OnInitReport()
    begin
        G := 'g0';
    end;

    var
        G: Text;
}

report 94347 "LT RQM Stored"
{
    ProcessingOnly = true;

    requestpage
    {
        SourceTable = "LT RQM Stored Row";

        layout
        {
            area(Content)
            {
                field(CTx; Tx)
                {
                    ApplicationArea = All;
                }
                field(CI; I)
                {
                    ApplicationArea = All;
                }
                field(CExpr; I + 1)
                {
                    ApplicationArea = All;
                }
                field(CRec; Rec.N3)
                {
                    ApplicationArea = All;
                }
                field(CDel; Lk)
                {
                    ApplicationArea = All;
                    trigger OnAssistEdit()
                    begin
                        Rec.DeleteAll();
                    end;
                }
                field(CDelU; Lk)
                {
                    ApplicationArea = All;
                    trigger OnAssistEdit()
                    begin
                        Rec.DeleteAll();
                        RequestOptionsPage.Update(false);
                    end;
                }
                field(CFil; Lk)
                {
                    ApplicationArea = All;
                    trigger OnAssistEdit()
                    begin
                        Rec.SetRange(PK, 'none');
                    end;
                }
                field(CFilU; Lk)
                {
                    ApplicationArea = All;
                    trigger OnAssistEdit()
                    begin
                        Rec.SetRange(PK, 'none');
                        RequestOptionsPage.Update(false);
                    end;
                }
                field(CRejDel; Ro)
                {
                    ApplicationArea = All;
                    trigger OnValidate()
                    begin
                        Rec.DeleteAll();
                        Error('gone');
                    end;
                }
                field(CRejFil; Ro)
                {
                    ApplicationArea = All;
                    trigger OnValidate()
                    begin
                        Rec.SetRange(PK, 'none');
                        Error('gone');
                    end;
                }
                field(CRejIns; Ro)
                {
                    ApplicationArea = All;
                    trigger OnValidate()
                    begin
                        Rec.Init();
                        Rec.PK := 'Z';
                        Rec.N3 := 'z0';
                        Rec.Insert();
                        Error('gone');
                    end;
                }
            }
        }

        var
            Tx: Text;
            I: Integer;
            Lk: Text;
            Ro: Text;

        trigger OnOpenPage()
        begin
            Rec.DeleteAll();
            Rec.Init();
            Rec.PK := 'A';
            Rec.N3 := 'n0';
            Rec.Insert();
            Tx := 'o0';
            I := 5;
        end;

        trigger OnQueryClosePage(CloseAction: Action): Boolean
        var
            Trace: Codeunit "SH Trace";
        begin
            Trace.Add('query tx=' + Tx);
            exit(true);
        end;
    }
}

report 94367 "LT RQM Open Deleted"
{
    ProcessingOnly = true;

    requestpage
    {
        SourceTable = "LT RQM Row";
        SourceTableTemporary = true;

        layout
        {
            area(Content)
            {
                field(CTx; Tx)
                {
                    ApplicationArea = All;
                }
                field(CI; I)
                {
                    ApplicationArea = All;
                }
                field(CExpr; I + 1)
                {
                    ApplicationArea = All;
                }
            }
        }

        var
            Tx: Text;
            I: Integer;

        trigger OnOpenPage()
        begin
            Rec.Init();
            Rec.PK := 'A';
            Rec.N3 := 'n0';
            Rec.Insert();
            Rec.DeleteAll();
            Tx := 'o0';
            I := 5;
        end;

        trigger OnQueryClosePage(CloseAction: Action): Boolean
        var
            Trace: Codeunit "SH Trace";
        begin
            Trace.Add('query tx=' + Tx);
            exit(true);
        end;
    }
}

report 94368 "LT RQM Open Filtered"
{
    ProcessingOnly = true;

    requestpage
    {
        SourceTable = "LT RQM Row";
        SourceTableTemporary = true;

        layout
        {
            area(Content)
            {
                field(CTx; Tx)
                {
                    ApplicationArea = All;
                }
                field(CI; I)
                {
                    ApplicationArea = All;
                }
                field(CExpr; I + 1)
                {
                    ApplicationArea = All;
                }
            }
        }

        var
            Tx: Text;
            I: Integer;

        trigger OnOpenPage()
        begin
            Rec.Init();
            Rec.PK := 'A';
            Rec.N3 := 'n0';
            Rec.Insert();
            Rec.SetRange(PK, 'none');
            Tx := 'o0';
            I := 5;
        end;

        trigger OnQueryClosePage(CloseAction: Action): Boolean
        var
            Trace: Codeunit "SH Trace";
        begin
            Trace.Add('query tx=' + Tx);
            exit(true);
        end;
    }
}

report 94369 "LT RQM View Filtered"
{
    ProcessingOnly = true;

    requestpage
    {
        SourceTable = "LT RQM Stored Row";
        SourceTableView = where(N3 = const('none'));

        layout
        {
            area(Content)
            {
                field(CTx; Tx)
                {
                    ApplicationArea = All;
                }
                field(CI; I)
                {
                    ApplicationArea = All;
                }
                field(CExpr; I + 1)
                {
                    ApplicationArea = All;
                }
            }
        }

        var
            Tx: Text;
            I: Integer;

        trigger OnOpenPage()
        begin
            Rec.DeleteAll();
            Rec.Init();
            Rec.PK := 'A';
            Rec.N3 := 'n0';
            Rec.Insert();
            Tx := 'o0';
            I := 5;
        end;

        trigger OnQueryClosePage(CloseAction: Action): Boolean
        var
            Trace: Codeunit "SH Trace";
        begin
            Trace.Add('query tx=' + Tx);
            exit(true);
        end;
    }
}

report 94348 "LT RQM Mirror"
{
    ProcessingOnly = true;

    requestpage
    {
        SourceTable = "LT RQM Row";
        SourceTableTemporary = true;

        layout
        {
            area(Content)
            {
                field(COth; Oth)
                {
                    ApplicationArea = All;
                }
                field(CZ; Z)
                {
                    ApplicationArea = All;
                }
                field(CG; G)
                {
                    ApplicationArea = All;
                }
            }
        }
        actions
        {
            area(Processing)
            {
                action(ANone)
                {
                    ApplicationArea = All;
                    trigger OnAction()
                    var
                        Trace: Codeunit "SH Trace";
                    begin
                        Trace.Add('none');
                    end;
                }
            }
        }

        var
            Oth: Text;

        protected var
            Z: Text;

        trigger OnOpenPage()
        begin
            Oth := 'p0';
            Z := 'z0';
        end;

        trigger OnQueryClosePage(CloseAction: Action): Boolean
        var
            Trace: Codeunit "SH Trace";
        begin
            Trace.Add('query oth=' + Oth + ' z=' + Z + ' g=' + G);
            exit(true);
        end;
    }

    trigger OnInitReport()
    begin
        G := 'g0';
    end;

    trigger OnPreReport()
    var
        Trace: Codeunit "SH Trace";
    begin
        Trace.Add('run g=' + G);
    end;

    protected var
        G: Text;
}

reportextension 94341 "LT RQM Mirror X" extends "LT RQM Mirror"
{
    requestpage
    {
        layout
        {
            addlast(Content)
            {
                field(EZ; Z)
                {
                    ApplicationArea = All;
                }
                field(EG; G)
                {
                    ApplicationArea = All;
                }
                field(EOwn; Own)
                {
                    ApplicationArea = All;
                }
                field(EExpr; Own + '!')
                {
                    ApplicationArea = All;
                }
            }
        }

        var
            Own: Text;

        trigger OnOpenPage()
        begin
            Own := 'e0';
        end;
    }
}

report 94349 "LT RQM Mirror Run"
{
    ProcessingOnly = true;

    requestpage
    {
        SourceTable = "LT RQM Row";
        SourceTableTemporary = true;

        layout
        {
            area(Content)
            {
                field(COth; Oth)
                {
                    ApplicationArea = All;
                }
                field(CZ; Z)
                {
                    ApplicationArea = All;
                }
                field(CG; G)
                {
                    ApplicationArea = All;
                }
            }
        }
        actions
        {
            area(Processing)
            {
                action(ANone)
                {
                    ApplicationArea = All;
                    trigger OnAction()
                    var
                        Trace: Codeunit "SH Trace";
                    begin
                        Trace.Add('none');
                    end;
                }
            }
        }

        var
            Oth: Text;

        protected var
            Z: Text;

        trigger OnOpenPage()
        begin
            Oth := 'p0';
            Z := 'z0';
        end;

        trigger OnQueryClosePage(CloseAction: Action): Boolean
        var
            Trace: Codeunit "SH Trace";
        begin
            Trace.Add('query oth=' + Oth + ' z=' + Z + ' g=' + G);
            exit(true);
        end;
    }

    trigger OnInitReport()
    begin
        G := 'g0';
    end;

    trigger OnPreReport()
    var
        Trace: Codeunit "SH Trace";
    begin
        Trace.Add('run g=' + G);
    end;

    protected var
        G: Text;
}

reportextension 94342 "LT RQM Mirror Run X" extends "LT RQM Mirror Run"
{
    requestpage
    {
        layout
        {
            addlast(Content)
            {
                field(EZ; Z)
                {
                    ApplicationArea = All;
                }
                field(EG; G)
                {
                    ApplicationArea = All;
                }
                field(EOwn; Own)
                {
                    ApplicationArea = All;
                }
                field(EExpr; Own + '!')
                {
                    ApplicationArea = All;
                }
            }
        }

        var
            Own: Text;

        trigger OnOpenPage()
        begin
            Own := 'e0';
        end;
    }

    trigger OnPreReport()
    var
        Trace: Codeunit "SH Trace";
    begin
        Trace.Add('xpre');
    end;
}

codeunit 94341 "LT RQM Row Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Trace: Codeunit "SH Trace";
        Mode: Text;
        Opens: Integer;

    [Test]
    [HandlerFunctions('H_Empty')]
    procedure EmptyRead()
    begin
        Trace.Reset();
        Mode := 'EmptyRead';
        Opens := 0;
        Report.Run(Report::"LT RQM Empty");
        AssertTrace('CTx=;COth=;CI=;CB=;CDa=;CDc=;CTm=;CExpr=;CCat=;CRw=;CRec=;CG=;query tx=o0 oth=p0 i=5 rw=rw1 g=g0 ro=r0 rows=0;');
    end;

    [Test]
    [HandlerFunctions('H_Empty')]
    procedure EmptyAsboolCb()
    begin
        Trace.Reset();
        Mode := 'EmptyAsboolCb';
        Opens := 0;
        Report.Run(Report::"LT RQM Empty");
        AssertTrace('asBool CB=false;query tx=o0 oth=p0 i=5 rw=rw1 g=g0 ro=r0 rows=0;');
    end;

    [Test]
    [HandlerFunctions('H_Empty')]
    procedure EmptyAsdateCda()
    begin
        Trace.Reset();
        Mode := 'EmptyAsdateCda';
        Opens := 0;
        asserterror Report.Run(Report::"LT RQM Empty");
        Trace.Add('error=' + GetLastErrorText());
        AssertTrace('query tx=o0 oth=p0 i=5 rw=rw1 g=g0 ro=r0 rows=0;error=Invalid Conversion. Source: DBNull, Destination: NavDate.;');
    end;

    [Test]
    [HandlerFunctions('H_Empty')]
    procedure EmptyEqualsCi5()
    begin
        Trace.Reset();
        Mode := 'EmptyEqualsCi5';
        Opens := 0;
        asserterror Report.Run(Report::"LT RQM Empty");
        Trace.Add('error=' + GetLastErrorText());
        AssertTrace('query tx=o0 oth=p0 i=5 rw=rw1 g=g0 ro=r0 rows=0;error=AssertEquals for Field: CI Expected = ''5'', Actual = '''';');
    end;

    [Test]
    [HandlerFunctions('H_Empty')]
    procedure EmptyEqualsCiBlank()
    begin
        Trace.Reset();
        Mode := 'EmptyEqualsCiBlank';
        Opens := 0;
        Report.Run(Report::"LT RQM Empty");
        AssertTrace('equals CI blank ok;query tx=o0 oth=p0 i=5 rw=rw1 g=g0 ro=r0 rows=0;');
    end;

    [Test]
    [HandlerFunctions('H_Empty')]
    procedure EmptyEqualsCi0()
    begin
        Trace.Reset();
        Mode := 'EmptyEqualsCi0';
        Opens := 0;
        asserterror Report.Run(Report::"LT RQM Empty");
        Trace.Add('error=' + GetLastErrorText());
        AssertTrace('query tx=o0 oth=p0 i=5 rw=rw1 g=g0 ro=r0 rows=0;error=AssertEquals for Field: CI Expected = ''0'', Actual = '''';');
    end;

    [Test]
    [HandlerFunctions('H_Empty')]
    procedure EmptyEqualsCtxO0()
    begin
        Trace.Reset();
        Mode := 'EmptyEqualsCtxO0';
        Opens := 0;
        asserterror Report.Run(Report::"LT RQM Empty");
        Trace.Add('error=' + GetLastErrorText());
        AssertTrace('query tx=o0 oth=p0 i=5 rw=rw1 g=g0 ro=r0 rows=0;error=AssertEquals for Field: CTx Expected = ''o0'', Actual = '''';');
    end;

    [Test]
    [HandlerFunctions('H_Empty')]
    procedure EmptyEqualsCtxBlank()
    begin
        Trace.Reset();
        Mode := 'EmptyEqualsCtxBlank';
        Opens := 0;
        Report.Run(Report::"LT RQM Empty");
        AssertTrace('equals CTx blank ok;query tx=o0 oth=p0 i=5 rw=rw1 g=g0 ro=r0 rows=0;');
    end;

    [Test]
    [HandlerFunctions('H_Empty')]
    procedure EmptyEqualsCbTrue()
    begin
        Trace.Reset();
        Mode := 'EmptyEqualsCbTrue';
        Opens := 0;
        asserterror Report.Run(Report::"LT RQM Empty");
        Trace.Add('error=' + GetLastErrorText());
        AssertTrace('query tx=o0 oth=p0 i=5 rw=rw1 g=g0 ro=r0 rows=0;error=AssertEquals for Field: CB Expected = ''Yes'', Actual = '''';');
    end;

    [Test]
    [HandlerFunctions('H_Empty')]
    procedure EmptyEqualsCda()
    begin
        Trace.Reset();
        Mode := 'EmptyEqualsCda';
        Opens := 0;
        asserterror Report.Run(Report::"LT RQM Empty");
        Trace.Add('error=' + GetLastErrorText());
        AssertTrace('query tx=o0 oth=p0 i=5 rw=rw1 g=g0 ro=r0 rows=0;error=AssertEquals for Field: CDa Expected = ''1/5/2026'', Actual = '''';');
    end;

    [Test]
    [HandlerFunctions('H_Empty')]
    procedure EmptyProperties()
    begin
        Trace.Reset();
        Mode := 'EmptyProperties';
        Opens := 0;
        Report.Run(Report::"LT RQM Empty");
        AssertTrace('CEn enabled=true;CDis enabled=false;CEd editable=true;CVis visible=true;CHid visible=false;CEn=;CVis=;query tx=o0 oth=p0 i=5 rw=rw1 g=g0 ro=r0 rows=0;');
    end;

    [Test]
    [HandlerFunctions('H_Empty')]
    procedure EmptyProcedureSource()
    begin
        Trace.Reset();
        Mode := 'EmptyProcedureSource';
        Opens := 0;
        Report.Run(Report::"LT RQM Empty");
        AssertTrace('CTx=;CSrc=;CSrc2=;query tx=o0 oth=p0 i=5 rw=rw1 g=g0 ro=r0 rows=0;');
    end;

    [Test]
    [HandlerFunctions('H_Empty')]
    procedure EmptyRunRequestPage()
    var
        Parameters: Text;
    begin
        Trace.Reset();
        Mode := 'EmptyRunRequestPage';
        Opens := 0;
        Parameters := Report.RunRequestPage(Report::"LT RQM Empty");
        Trace.Add('options=' + Options(Parameters));
        AssertTrace('CTx=;CI=;CB=;CExpr=;CRw=;CRec=;CSrc=;query tx=o0 oth=p0 i=5 rw=rw1 g=g0 ro=r0 rows=0;options=<Field name="Tx">o0</Field><Field name="Oth">p0</Field><Field name="I">5</Field><Field name="B">true</Field><Field name="Da">2026-01-05</Field><Field name="Dc">1.5</Field><Field name="Tm">12:30:00</Field><Field name="Rw.N3">rw1</Field><Field name="Lk">l0</Field><Field name="Ro">r0</Field><Field name="G">g0</Field>;');
    end;

    [Test]
    [HandlerFunctions('H_Empty')]
    procedure EmptyCancel()
    begin
        Trace.Reset();
        Mode := 'EmptyCancel';
        Opens := 0;
        Report.Run(Report::"LT RQM Empty");
        AssertTrace('CTx=;CI=;query tx=o0 oth=p0 i=5 rw=rw1 g=g0 ro=r0 rows=0;');
    end;

    [Test]
    [HandlerFunctions('H_Rows')]
    procedure RowRead()
    begin
        Trace.Reset();
        Mode := 'RowRead';
        Opens := 0;
        Report.Run(Report::"LT RQM Rows");
        AssertTrace('SRC;CTx=o0;COth=p0;CI=5;CB=Yes;CDa=1/5/2026;CDc=1.50;CTm=12:30:00 PM;CExpr=6;CCat=o0!;CRw=rw1;CRec=n0;CSrc=s;query tx=o0 oth=p0 i=5 rw=rw1 g=g0 ro=r0 rows=1;');
    end;

    [Test]
    [HandlerFunctions('H_Rows')]
    procedure RowTypedRead()
    begin
        Trace.Reset();
        Mode := 'RowTypedRead';
        Opens := 0;
        Report.Run(Report::"LT RQM Rows");
        AssertTrace('SRC;asInt CI=5;asInt CExpr=6;asBool CB=true;asDate CDa=2026-01-05;asDec CDc=1.5;asTime CTm=12:30:00;equals CI 5 ok;equals CI blank ERR AssertEquals for Field: CI Expected = '''', Actual = ''5'';equals CI 0 ERR AssertEquals for Field: CI Expected = ''0'', Actual = ''5'';equals CTx o0 ok;equals CTx blank ERR AssertEquals for Field: CTx Expected = '''', Actual = ''o0'';equals CB true ok;equals CDa ok;query tx=o0 oth=p0 i=5 rw=rw1 g=g0 ro=r0 rows=1;');
    end;

    [Test]
    [HandlerFunctions('H_Rows')]
    procedure RowProperties()
    begin
        Trace.Reset();
        Mode := 'RowProperties';
        Opens := 0;
        Report.Run(Report::"LT RQM Rows");
        AssertTrace('SRC;CEn enabled=true;CDis enabled=false;CEd editable=true;CVis visible=true;CHid visible=false;CEn=o0;CVis=o0;query tx=o0 oth=p0 i=5 rw=rw1 g=g0 ro=r0 rows=1;');
    end;

    [Test]
    [HandlerFunctions('H_Rows')]
    procedure RowRunRequestPage()
    var
        Parameters: Text;
    begin
        Trace.Reset();
        Mode := 'RowRunRequestPage';
        Opens := 0;
        Parameters := Report.RunRequestPage(Report::"LT RQM Rows");
        Trace.Add('options=' + Options(Parameters));
        AssertTrace('SRC;CTx=o0;CI=5;CB=Yes;CExpr=6;CRw=rw1;CRec=n0;CSrc=s;query tx=o0 oth=p0 i=5 rw=rw1 g=g0 ro=r0 rows=1;options=<Field name="Tx">o0</Field><Field name="Oth">p0</Field><Field name="I">5</Field><Field name="B">true</Field><Field name="Da">2026-01-05</Field><Field name="Dc">1.5</Field><Field name="Tm">12:30:00</Field><Field name="Rw.N3">rw1</Field><Field name="Lk">l0</Field><Field name="Ro">r0</Field>;');
    end;

    [Test]
    [HandlerFunctions('H_Rows')]
    procedure EmptiedDel()
    begin
        Trace.Reset();
        Mode := 'EmptiedDel';
        Opens := 0;
        Report.Run(Report::"LT RQM Rows");
        AssertTrace('SRC;CTx=o0;SRC;AssistEdit CDel ok;CTx=o0;CI=5;CB=Yes;CExpr=6;CRw=rw1;CRec=;CSrc=s;CEn enabled=true;query tx=o0 oth=p0 i=5 rw=rw1 g=g0 ro=r0 rows=0;');
    end;

    [Test]
    [HandlerFunctions('H_Rows')]
    procedure EmptiedDelU()
    begin
        Trace.Reset();
        Mode := 'EmptiedDelU';
        Opens := 0;
        Report.Run(Report::"LT RQM Rows");
        AssertTrace('SRC;CTx=o0;SRC;AssistEdit CDelU ok;CTx=o0;CI=5;CB=Yes;CExpr=6;CRw=rw1;CRec=;CSrc=s;CEn enabled=true;query tx=o0 oth=p0 i=5 rw=rw1 g=g0 ro=r0 rows=0;');
    end;

    [Test]
    [HandlerFunctions('H_Rows')]
    procedure EmptiedFil()
    begin
        Trace.Reset();
        Mode := 'EmptiedFil';
        Opens := 0;
        Report.Run(Report::"LT RQM Rows");
        AssertTrace('SRC;CTx=o0;SRC;AssistEdit CFil ok;CTx=o0;CI=5;CB=Yes;CExpr=6;CRw=rw1;CRec=;CSrc=s;CEn enabled=true;query tx=o0 oth=p0 i=5 rw=rw1 g=g0 ro=r0 rows=0;');
    end;

    [Test]
    [HandlerFunctions('H_Rows')]
    procedure EmptiedFilU()
    begin
        Trace.Reset();
        Mode := 'EmptiedFilU';
        Opens := 0;
        Report.Run(Report::"LT RQM Rows");
        AssertTrace('SRC;CTx=o0;SRC;AssistEdit CFilU ok;CTx=o0;CI=5;CB=Yes;CExpr=6;CRw=rw1;CRec=;CSrc=s;CEn enabled=true;query tx=o0 oth=p0 i=5 rw=rw1 g=g0 ro=r0 rows=0;');
    end;

    [Test]
    [HandlerFunctions('H_Rows')]
    procedure EmptiedRejDel()
    begin
        Trace.Reset();
        Mode := 'EmptiedRejDel';
        Opens := 0;
        Report.Run(Report::"LT RQM Rows");
        AssertTrace('SRC;CTx=o0;set CRejDel ERR Validation error for Field: CRejDel,  Message = ''gone'';CTx=o0;CI=5;CB=Yes;CExpr=6;CRw=rw1;CRec=n0;CSrc=s;CEn enabled=true;query tx=o0 oth=p0 i=5 rw=rw1 g=g0 ro=r0 rows=0;');
    end;

    [Test]
    [HandlerFunctions('H_Rows')]
    procedure EmptiedRejFil()
    begin
        Trace.Reset();
        Mode := 'EmptiedRejFil';
        Opens := 0;
        Report.Run(Report::"LT RQM Rows");
        AssertTrace('SRC;CTx=o0;set CRejFil ERR Validation error for Field: CRejFil,  Message = ''gone'';CTx=o0;CI=5;CB=Yes;CExpr=6;CRw=rw1;CRec=n0;CSrc=s;CEn enabled=true;query tx=o0 oth=p0 i=5 rw=rw1 g=g0 ro=r0 rows=1;');
    end;

    [Test]
    [HandlerFunctions('H_Rows')]
    procedure EmptiedThenRowAgain()
    begin
        Trace.Reset();
        Mode := 'EmptiedThenRowAgain';
        Opens := 0;
        Report.Run(Report::"LT RQM Rows");
        AssertTrace('SRC;set CRejDel ERR Validation error for Field: CRejDel,  Message = ''gone'';CTx=o0;set CRejIns ERR Validation error for Field: CRejIns,  Message = ''gone'';CTx=o0;CI=5;CRec=n0;query tx=o0 oth=p0 i=5 rw=rw1 g=g0 ro=r0 rows=1;');
    end;

    [Test]
    [HandlerFunctions('H_Rows')]
    procedure EmptiedRunRequestPage()
    var
        Parameters: Text;
    begin
        Trace.Reset();
        Mode := 'EmptiedRunRequestPage';
        Opens := 0;
        Parameters := Report.RunRequestPage(Report::"LT RQM Rows");
        Trace.Add('options=' + Options(Parameters));
        AssertTrace('SRC;set CRejFil ERR Validation error for Field: CRejFil,  Message = ''gone'';CTx=o0;CI=5;CB=Yes;CExpr=6;CRw=rw1;CRec=n0;query tx=o0 oth=p0 i=5 rw=rw1 g=g0 ro=r0 rows=1;options=<Field name="Tx">o0</Field><Field name="Oth">p0</Field><Field name="I">5</Field><Field name="B">true</Field><Field name="Da">2026-01-05</Field><Field name="Dc">1.5</Field><Field name="Tm">12:30:00</Field><Field name="Rw.N3">rw1</Field><Field name="Lk">l0</Field><Field name="Ro">r0</Field>;');
    end;

    [Test]
    [HandlerFunctions('H_Stored')]
    procedure StoredEmptiedDel()
    begin
        Trace.Reset();
        Mode := 'StoredEmptiedDel';
        Opens := 0;
        Report.Run(Report::"LT RQM Stored");
        AssertTrace('CTx=o0;AssistEdit CDel ok;CTx=o0;CI=5;CExpr=6;CRec=;query tx=o0;');
    end;

    [Test]
    [HandlerFunctions('H_Stored')]
    procedure StoredEmptiedFilU()
    begin
        Trace.Reset();
        Mode := 'StoredEmptiedFilU';
        Opens := 0;
        Report.Run(Report::"LT RQM Stored");
        AssertTrace('CTx=o0;AssistEdit CFilU ok;CTx=o0;CI=5;CExpr=6;CRec=;query tx=o0;');
    end;

    [Test]
    [HandlerFunctions('H_Stored')]
    procedure StoredEmptiedRejDel()
    begin
        Trace.Reset();
        Mode := 'StoredEmptiedRejDel';
        Opens := 0;
        Report.Run(Report::"LT RQM Stored");
        AssertTrace('CTx=o0;set CRejDel ERR Validation error for Field: CRejDel,  Message = ''gone'';CTx=o0;CI=5;CExpr=6;CRec=n0;query tx=o0;');
    end;

    [Test]
    [HandlerFunctions('H_Stored')]
    procedure StoredEmptiedRejFil()
    begin
        Trace.Reset();
        Mode := 'StoredEmptiedRejFil';
        Opens := 0;
        Report.Run(Report::"LT RQM Stored");
        AssertTrace('CTx=o0;set CRejFil ERR Validation error for Field: CRejFil,  Message = ''gone'';CTx=o0;CI=5;CExpr=6;CRec=n0;query tx=o0;');
    end;

    [Test]
    [HandlerFunctions('H_OpenDeleted')]
    procedure OnOpenOpenDeleted()
    begin
        Trace.Reset();
        Mode := 'OnOpenOpenDeleted';
        Opens := 0;
        Report.Run(Report::"LT RQM Open Deleted");
        AssertTrace('CTx=;CI=;CExpr=;query tx=o0;');
    end;

    [Test]
    [HandlerFunctions('H_OpenFiltered')]
    procedure OnOpenOpenFiltered()
    begin
        Trace.Reset();
        Mode := 'OnOpenOpenFiltered';
        Opens := 0;
        Report.Run(Report::"LT RQM Open Filtered");
        AssertTrace('CTx=;CI=;CExpr=;query tx=o0;');
    end;

    [Test]
    [HandlerFunctions('H_ViewFiltered')]
    procedure OnOpenViewFiltered()
    begin
        Trace.Reset();
        Mode := 'OnOpenViewFiltered';
        Opens := 0;
        Report.Run(Report::"LT RQM View Filtered");
        AssertTrace('CTx=o0;CI=5;CExpr=6;query tx=o0;');
    end;

    [Test]
    [HandlerFunctions('H_Stored')]
    procedure StoredRowRead()
    begin
        Trace.Reset();
        Mode := 'StoredRowRead';
        Opens := 0;
        Report.Run(Report::"LT RQM Stored");
        AssertTrace('CTx=o0;CI=5;CExpr=6;CRec=n0;query tx=o0;');
    end;

    [Test]
    [HandlerFunctions('H_Boom')]
    procedure EmptyProcedureRaises()
    begin
        Trace.Reset();
        Mode := 'EmptyProcedureRaises';
        Opens := 0;
        Report.Run(Report::"LT RQM Boom");
        AssertTrace('CTx=;CBoom=;CTx again=;CSrc=;');
    end;

    [Test]
    [HandlerFunctions('H_BoomRow')]
    procedure RowProcedureRaises()
    begin
        Trace.Reset();
        Mode := 'RowProcedureRaises';
        Opens := 0;
        asserterror Report.Run(Report::"LT RQM Boom Row");
        Trace.Add('error=' + GetLastErrorText());
        AssertTrace('BOOM;error=boom;');
    end;

    [Test]
    [HandlerFunctions('H_Layout')]
    procedure LayoutReportRead()
    begin
        Trace.Reset();
        Mode := 'LayoutReportRead';
        Opens := 0;
        Report.Run(Report::"LT RQM Layout");
        AssertTrace('CTx=;CI=;CExpr=;query tx=o0;');
    end;

    [Test]
    [HandlerFunctions('H_Layout')]
    procedure LayoutRunRequestPage()
    var
        Parameters: Text;
    begin
        Trace.Reset();
        Mode := 'LayoutRunRequestPage';
        Opens := 0;
        Parameters := Report.RunRequestPage(Report::"LT RQM Layout");
        Trace.Add('options=' + Options(Parameters));
        AssertTrace('CTx=;CI=;CExpr=;query tx=o0;options=<Field name="Tx">o0</Field><Field name="I">5</Field>;');
    end;

    [RequestPageHandler]
    procedure H_Empty(var Page: TestRequestPage "LT RQM Empty")
    begin
        case Mode of
            'EmptyRead':
                begin
                    if not Try1(Page) then
                        Trace.Add('CTx ERR ' + GetLastErrorText());
                    if not Try2(Page) then
                        Trace.Add('COth ERR ' + GetLastErrorText());
                    if not Try3(Page) then
                        Trace.Add('CI ERR ' + GetLastErrorText());
                    if not Try4(Page) then
                        Trace.Add('CB ERR ' + GetLastErrorText());
                    if not Try5(Page) then
                        Trace.Add('CDa ERR ' + GetLastErrorText());
                    if not Try6(Page) then
                        Trace.Add('CDc ERR ' + GetLastErrorText());
                    if not Try7(Page) then
                        Trace.Add('CTm ERR ' + GetLastErrorText());
                    if not Try8(Page) then
                        Trace.Add('CExpr ERR ' + GetLastErrorText());
                    if not Try9(Page) then
                        Trace.Add('CCat ERR ' + GetLastErrorText());
                    if not Try10(Page) then
                        Trace.Add('CRw ERR ' + GetLastErrorText());
                    if not Try11(Page) then
                        Trace.Add('CRec ERR ' + GetLastErrorText());
                    if not Try12(Page) then
                        Trace.Add('CG ERR ' + GetLastErrorText());
                    Page.OK().Invoke();
                end;
            'EmptyAsboolCb':
                begin
                    Trace.Add('asBool CB=' + Format(Format(Page.CB.AsBoolean(), 0, 9)));
                    Page.OK().Invoke();
                end;
            'EmptyAsdateCda':
                begin
                    Trace.Add('asDate CDa=' + Format(Format(Page.CDa.AsDate(), 0, 9)));
                    Page.OK().Invoke();
                end;
            'EmptyEqualsCi5':
                begin
                    Page.CI.AssertEquals(5);
                    Trace.Add('equals CI 5 ok');
                    Page.OK().Invoke();
                end;
            'EmptyEqualsCiBlank':
                begin
                    Page.CI.AssertEquals('');
                    Trace.Add('equals CI blank ok');
                    Page.OK().Invoke();
                end;
            'EmptyEqualsCi0':
                begin
                    Page.CI.AssertEquals(0);
                    Trace.Add('equals CI 0 ok');
                    Page.OK().Invoke();
                end;
            'EmptyEqualsCtxO0':
                begin
                    Page.CTx.AssertEquals('o0');
                    Trace.Add('equals CTx o0 ok');
                    Page.OK().Invoke();
                end;
            'EmptyEqualsCtxBlank':
                begin
                    Page.CTx.AssertEquals('');
                    Trace.Add('equals CTx blank ok');
                    Page.OK().Invoke();
                end;
            'EmptyEqualsCbTrue':
                begin
                    Page.CB.AssertEquals(true);
                    Trace.Add('equals CB true ok');
                    Page.OK().Invoke();
                end;
            'EmptyEqualsCda':
                begin
                    Page.CDa.AssertEquals(20260105D);
                    Trace.Add('equals CDa ok');
                    Page.OK().Invoke();
                end;
            'EmptyProperties':
                begin
                    if not Try13(Page) then
                        Trace.Add('CEn enabled ERR ' + GetLastErrorText());
                    if not Try14(Page) then
                        Trace.Add('CDis enabled ERR ' + GetLastErrorText());
                    if not Try15(Page) then
                        Trace.Add('CEd editable ERR ' + GetLastErrorText());
                    if not Try16(Page) then
                        Trace.Add('CVis visible ERR ' + GetLastErrorText());
                    if not Try17(Page) then
                        Trace.Add('CHid visible ERR ' + GetLastErrorText());
                    if not Try18(Page) then
                        Trace.Add('CEn ERR ' + GetLastErrorText());
                    if not Try19(Page) then
                        Trace.Add('CVis ERR ' + GetLastErrorText());
                    Page.OK().Invoke();
                end;
            'EmptyProcedureSource':
                begin
                    if not Try1(Page) then
                        Trace.Add('CTx ERR ' + GetLastErrorText());
                    if not Try20(Page) then
                        Trace.Add('CSrc ERR ' + GetLastErrorText());
                    if not Try21(Page) then
                        Trace.Add('CSrc2 ERR ' + GetLastErrorText());
                    Page.OK().Invoke();
                end;
            'EmptyRunRequestPage':
                begin
                    if not Try1(Page) then
                        Trace.Add('CTx ERR ' + GetLastErrorText());
                    if not Try3(Page) then
                        Trace.Add('CI ERR ' + GetLastErrorText());
                    if not Try4(Page) then
                        Trace.Add('CB ERR ' + GetLastErrorText());
                    if not Try8(Page) then
                        Trace.Add('CExpr ERR ' + GetLastErrorText());
                    if not Try10(Page) then
                        Trace.Add('CRw ERR ' + GetLastErrorText());
                    if not Try11(Page) then
                        Trace.Add('CRec ERR ' + GetLastErrorText());
                    if not Try20(Page) then
                        Trace.Add('CSrc ERR ' + GetLastErrorText());
                    Page.OK().Invoke();
                end;
            'EmptyCancel':
                begin
                    if not Try1(Page) then
                        Trace.Add('CTx ERR ' + GetLastErrorText());
                    if not Try3(Page) then
                        Trace.Add('CI ERR ' + GetLastErrorText());
                    Page.Cancel().Invoke();
                end;
        end;
    end;

    [RequestPageHandler]
    procedure H_Rows(var Page: TestRequestPage "LT RQM Rows")
    begin
        case Mode of
            'RowRead':
                begin
                    if not Try22(Page) then
                        Trace.Add('CTx ERR ' + GetLastErrorText());
                    if not Try23(Page) then
                        Trace.Add('COth ERR ' + GetLastErrorText());
                    if not Try24(Page) then
                        Trace.Add('CI ERR ' + GetLastErrorText());
                    if not Try25(Page) then
                        Trace.Add('CB ERR ' + GetLastErrorText());
                    if not Try26(Page) then
                        Trace.Add('CDa ERR ' + GetLastErrorText());
                    if not Try27(Page) then
                        Trace.Add('CDc ERR ' + GetLastErrorText());
                    if not Try28(Page) then
                        Trace.Add('CTm ERR ' + GetLastErrorText());
                    if not Try29(Page) then
                        Trace.Add('CExpr ERR ' + GetLastErrorText());
                    if not Try30(Page) then
                        Trace.Add('CCat ERR ' + GetLastErrorText());
                    if not Try31(Page) then
                        Trace.Add('CRw ERR ' + GetLastErrorText());
                    if not Try32(Page) then
                        Trace.Add('CRec ERR ' + GetLastErrorText());
                    if not Try33(Page) then
                        Trace.Add('CSrc ERR ' + GetLastErrorText());
                    Page.OK().Invoke();
                end;
            'RowTypedRead':
                begin
                    if not Try34(Page) then
                        Trace.Add('asInt CI ERR ' + GetLastErrorText());
                    if not Try35(Page) then
                        Trace.Add('asInt CExpr ERR ' + GetLastErrorText());
                    if not Try36(Page) then
                        Trace.Add('asBool CB ERR ' + GetLastErrorText());
                    if not Try37(Page) then
                        Trace.Add('asDate CDa ERR ' + GetLastErrorText());
                    if not Try38(Page) then
                        Trace.Add('asDec CDc ERR ' + GetLastErrorText());
                    if not Try39(Page) then
                        Trace.Add('asTime CTm ERR ' + GetLastErrorText());
                    if not Try40(Page) then
                        Trace.Add('equals CI 5 ERR ' + GetLastErrorText());
                    if not Try41(Page) then
                        Trace.Add('equals CI blank ERR ' + GetLastErrorText());
                    if not Try42(Page) then
                        Trace.Add('equals CI 0 ERR ' + GetLastErrorText());
                    if not Try43(Page) then
                        Trace.Add('equals CTx o0 ERR ' + GetLastErrorText());
                    if not Try44(Page) then
                        Trace.Add('equals CTx blank ERR ' + GetLastErrorText());
                    if not Try45(Page) then
                        Trace.Add('equals CB true ERR ' + GetLastErrorText());
                    if not Try46(Page) then
                        Trace.Add('equals CDa ERR ' + GetLastErrorText());
                    Page.OK().Invoke();
                end;
            'RowProperties':
                begin
                    if not Try47(Page) then
                        Trace.Add('CEn enabled ERR ' + GetLastErrorText());
                    if not Try48(Page) then
                        Trace.Add('CDis enabled ERR ' + GetLastErrorText());
                    if not Try49(Page) then
                        Trace.Add('CEd editable ERR ' + GetLastErrorText());
                    if not Try50(Page) then
                        Trace.Add('CVis visible ERR ' + GetLastErrorText());
                    if not Try51(Page) then
                        Trace.Add('CHid visible ERR ' + GetLastErrorText());
                    if not Try52(Page) then
                        Trace.Add('CEn ERR ' + GetLastErrorText());
                    if not Try53(Page) then
                        Trace.Add('CVis ERR ' + GetLastErrorText());
                    Page.OK().Invoke();
                end;
            'RowRunRequestPage':
                begin
                    if not Try22(Page) then
                        Trace.Add('CTx ERR ' + GetLastErrorText());
                    if not Try24(Page) then
                        Trace.Add('CI ERR ' + GetLastErrorText());
                    if not Try25(Page) then
                        Trace.Add('CB ERR ' + GetLastErrorText());
                    if not Try29(Page) then
                        Trace.Add('CExpr ERR ' + GetLastErrorText());
                    if not Try31(Page) then
                        Trace.Add('CRw ERR ' + GetLastErrorText());
                    if not Try32(Page) then
                        Trace.Add('CRec ERR ' + GetLastErrorText());
                    if not Try33(Page) then
                        Trace.Add('CSrc ERR ' + GetLastErrorText());
                    Page.OK().Invoke();
                end;
            'EmptiedDel':
                begin
                    if not Try22(Page) then
                        Trace.Add('CTx ERR ' + GetLastErrorText());
                    if not Try54(Page) then
                        Trace.Add('AssistEdit CDel ERR ' + GetLastErrorText());
                    if not Try22(Page) then
                        Trace.Add('CTx ERR ' + GetLastErrorText());
                    if not Try24(Page) then
                        Trace.Add('CI ERR ' + GetLastErrorText());
                    if not Try25(Page) then
                        Trace.Add('CB ERR ' + GetLastErrorText());
                    if not Try29(Page) then
                        Trace.Add('CExpr ERR ' + GetLastErrorText());
                    if not Try31(Page) then
                        Trace.Add('CRw ERR ' + GetLastErrorText());
                    if not Try32(Page) then
                        Trace.Add('CRec ERR ' + GetLastErrorText());
                    if not Try33(Page) then
                        Trace.Add('CSrc ERR ' + GetLastErrorText());
                    if not Try47(Page) then
                        Trace.Add('CEn enabled ERR ' + GetLastErrorText());
                    Page.OK().Invoke();
                end;
            'EmptiedDelU':
                begin
                    if not Try22(Page) then
                        Trace.Add('CTx ERR ' + GetLastErrorText());
                    if not Try55(Page) then
                        Trace.Add('AssistEdit CDelU ERR ' + GetLastErrorText());
                    if not Try22(Page) then
                        Trace.Add('CTx ERR ' + GetLastErrorText());
                    if not Try24(Page) then
                        Trace.Add('CI ERR ' + GetLastErrorText());
                    if not Try25(Page) then
                        Trace.Add('CB ERR ' + GetLastErrorText());
                    if not Try29(Page) then
                        Trace.Add('CExpr ERR ' + GetLastErrorText());
                    if not Try31(Page) then
                        Trace.Add('CRw ERR ' + GetLastErrorText());
                    if not Try32(Page) then
                        Trace.Add('CRec ERR ' + GetLastErrorText());
                    if not Try33(Page) then
                        Trace.Add('CSrc ERR ' + GetLastErrorText());
                    if not Try47(Page) then
                        Trace.Add('CEn enabled ERR ' + GetLastErrorText());
                    Page.OK().Invoke();
                end;
            'EmptiedFil':
                begin
                    if not Try22(Page) then
                        Trace.Add('CTx ERR ' + GetLastErrorText());
                    if not Try56(Page) then
                        Trace.Add('AssistEdit CFil ERR ' + GetLastErrorText());
                    if not Try22(Page) then
                        Trace.Add('CTx ERR ' + GetLastErrorText());
                    if not Try24(Page) then
                        Trace.Add('CI ERR ' + GetLastErrorText());
                    if not Try25(Page) then
                        Trace.Add('CB ERR ' + GetLastErrorText());
                    if not Try29(Page) then
                        Trace.Add('CExpr ERR ' + GetLastErrorText());
                    if not Try31(Page) then
                        Trace.Add('CRw ERR ' + GetLastErrorText());
                    if not Try32(Page) then
                        Trace.Add('CRec ERR ' + GetLastErrorText());
                    if not Try33(Page) then
                        Trace.Add('CSrc ERR ' + GetLastErrorText());
                    if not Try47(Page) then
                        Trace.Add('CEn enabled ERR ' + GetLastErrorText());
                    Page.OK().Invoke();
                end;
            'EmptiedFilU':
                begin
                    if not Try22(Page) then
                        Trace.Add('CTx ERR ' + GetLastErrorText());
                    if not Try57(Page) then
                        Trace.Add('AssistEdit CFilU ERR ' + GetLastErrorText());
                    if not Try22(Page) then
                        Trace.Add('CTx ERR ' + GetLastErrorText());
                    if not Try24(Page) then
                        Trace.Add('CI ERR ' + GetLastErrorText());
                    if not Try25(Page) then
                        Trace.Add('CB ERR ' + GetLastErrorText());
                    if not Try29(Page) then
                        Trace.Add('CExpr ERR ' + GetLastErrorText());
                    if not Try31(Page) then
                        Trace.Add('CRw ERR ' + GetLastErrorText());
                    if not Try32(Page) then
                        Trace.Add('CRec ERR ' + GetLastErrorText());
                    if not Try33(Page) then
                        Trace.Add('CSrc ERR ' + GetLastErrorText());
                    if not Try47(Page) then
                        Trace.Add('CEn enabled ERR ' + GetLastErrorText());
                    Page.OK().Invoke();
                end;
            'EmptiedRejDel':
                begin
                    if not Try22(Page) then
                        Trace.Add('CTx ERR ' + GetLastErrorText());
                    if not Try58(Page) then
                        Trace.Add('set CRejDel ERR ' + GetLastErrorText());
                    if not Try22(Page) then
                        Trace.Add('CTx ERR ' + GetLastErrorText());
                    if not Try24(Page) then
                        Trace.Add('CI ERR ' + GetLastErrorText());
                    if not Try25(Page) then
                        Trace.Add('CB ERR ' + GetLastErrorText());
                    if not Try29(Page) then
                        Trace.Add('CExpr ERR ' + GetLastErrorText());
                    if not Try31(Page) then
                        Trace.Add('CRw ERR ' + GetLastErrorText());
                    if not Try32(Page) then
                        Trace.Add('CRec ERR ' + GetLastErrorText());
                    if not Try33(Page) then
                        Trace.Add('CSrc ERR ' + GetLastErrorText());
                    if not Try47(Page) then
                        Trace.Add('CEn enabled ERR ' + GetLastErrorText());
                    Page.OK().Invoke();
                end;
            'EmptiedRejFil':
                begin
                    if not Try22(Page) then
                        Trace.Add('CTx ERR ' + GetLastErrorText());
                    if not Try59(Page) then
                        Trace.Add('set CRejFil ERR ' + GetLastErrorText());
                    if not Try22(Page) then
                        Trace.Add('CTx ERR ' + GetLastErrorText());
                    if not Try24(Page) then
                        Trace.Add('CI ERR ' + GetLastErrorText());
                    if not Try25(Page) then
                        Trace.Add('CB ERR ' + GetLastErrorText());
                    if not Try29(Page) then
                        Trace.Add('CExpr ERR ' + GetLastErrorText());
                    if not Try31(Page) then
                        Trace.Add('CRw ERR ' + GetLastErrorText());
                    if not Try32(Page) then
                        Trace.Add('CRec ERR ' + GetLastErrorText());
                    if not Try33(Page) then
                        Trace.Add('CSrc ERR ' + GetLastErrorText());
                    if not Try47(Page) then
                        Trace.Add('CEn enabled ERR ' + GetLastErrorText());
                    Page.OK().Invoke();
                end;
            'EmptiedThenRowAgain':
                begin
                    if not Try58(Page) then
                        Trace.Add('set CRejDel ERR ' + GetLastErrorText());
                    if not Try22(Page) then
                        Trace.Add('CTx ERR ' + GetLastErrorText());
                    if not Try60(Page) then
                        Trace.Add('set CRejIns ERR ' + GetLastErrorText());
                    if not Try22(Page) then
                        Trace.Add('CTx ERR ' + GetLastErrorText());
                    if not Try24(Page) then
                        Trace.Add('CI ERR ' + GetLastErrorText());
                    if not Try32(Page) then
                        Trace.Add('CRec ERR ' + GetLastErrorText());
                    Page.OK().Invoke();
                end;
            'EmptiedRunRequestPage':
                begin
                    if not Try59(Page) then
                        Trace.Add('set CRejFil ERR ' + GetLastErrorText());
                    if not Try22(Page) then
                        Trace.Add('CTx ERR ' + GetLastErrorText());
                    if not Try24(Page) then
                        Trace.Add('CI ERR ' + GetLastErrorText());
                    if not Try25(Page) then
                        Trace.Add('CB ERR ' + GetLastErrorText());
                    if not Try29(Page) then
                        Trace.Add('CExpr ERR ' + GetLastErrorText());
                    if not Try31(Page) then
                        Trace.Add('CRw ERR ' + GetLastErrorText());
                    if not Try32(Page) then
                        Trace.Add('CRec ERR ' + GetLastErrorText());
                    Page.OK().Invoke();
                end;
        end;
    end;

    [RequestPageHandler]
    procedure H_Stored(var Page: TestRequestPage "LT RQM Stored")
    begin
        case Mode of
            'StoredEmptiedDel':
                begin
                    if not Try61(Page) then
                        Trace.Add('CTx ERR ' + GetLastErrorText());
                    if not Try62(Page) then
                        Trace.Add('AssistEdit CDel ERR ' + GetLastErrorText());
                    if not Try61(Page) then
                        Trace.Add('CTx ERR ' + GetLastErrorText());
                    if not Try63(Page) then
                        Trace.Add('CI ERR ' + GetLastErrorText());
                    if not Try64(Page) then
                        Trace.Add('CExpr ERR ' + GetLastErrorText());
                    if not Try65(Page) then
                        Trace.Add('CRec ERR ' + GetLastErrorText());
                    Page.OK().Invoke();
                end;
            'StoredEmptiedFilU':
                begin
                    if not Try61(Page) then
                        Trace.Add('CTx ERR ' + GetLastErrorText());
                    if not Try66(Page) then
                        Trace.Add('AssistEdit CFilU ERR ' + GetLastErrorText());
                    if not Try61(Page) then
                        Trace.Add('CTx ERR ' + GetLastErrorText());
                    if not Try63(Page) then
                        Trace.Add('CI ERR ' + GetLastErrorText());
                    if not Try64(Page) then
                        Trace.Add('CExpr ERR ' + GetLastErrorText());
                    if not Try65(Page) then
                        Trace.Add('CRec ERR ' + GetLastErrorText());
                    Page.OK().Invoke();
                end;
            'StoredEmptiedRejDel':
                begin
                    if not Try61(Page) then
                        Trace.Add('CTx ERR ' + GetLastErrorText());
                    if not Try67(Page) then
                        Trace.Add('set CRejDel ERR ' + GetLastErrorText());
                    if not Try61(Page) then
                        Trace.Add('CTx ERR ' + GetLastErrorText());
                    if not Try63(Page) then
                        Trace.Add('CI ERR ' + GetLastErrorText());
                    if not Try64(Page) then
                        Trace.Add('CExpr ERR ' + GetLastErrorText());
                    if not Try65(Page) then
                        Trace.Add('CRec ERR ' + GetLastErrorText());
                    Page.OK().Invoke();
                end;
            'StoredEmptiedRejFil':
                begin
                    if not Try61(Page) then
                        Trace.Add('CTx ERR ' + GetLastErrorText());
                    if not Try68(Page) then
                        Trace.Add('set CRejFil ERR ' + GetLastErrorText());
                    if not Try61(Page) then
                        Trace.Add('CTx ERR ' + GetLastErrorText());
                    if not Try63(Page) then
                        Trace.Add('CI ERR ' + GetLastErrorText());
                    if not Try64(Page) then
                        Trace.Add('CExpr ERR ' + GetLastErrorText());
                    if not Try65(Page) then
                        Trace.Add('CRec ERR ' + GetLastErrorText());
                    Page.OK().Invoke();
                end;
            'StoredRowRead':
                begin
                    if not Try61(Page) then
                        Trace.Add('CTx ERR ' + GetLastErrorText());
                    if not Try63(Page) then
                        Trace.Add('CI ERR ' + GetLastErrorText());
                    if not Try64(Page) then
                        Trace.Add('CExpr ERR ' + GetLastErrorText());
                    if not Try65(Page) then
                        Trace.Add('CRec ERR ' + GetLastErrorText());
                    Page.OK().Invoke();
                end;
        end;
    end;

    [RequestPageHandler]
    procedure H_OpenDeleted(var Page: TestRequestPage "LT RQM Open Deleted")
    begin
        case Mode of
            'OnOpenOpenDeleted':
                begin
                    if not Try69(Page) then
                        Trace.Add('CTx ERR ' + GetLastErrorText());
                    if not Try70(Page) then
                        Trace.Add('CI ERR ' + GetLastErrorText());
                    if not Try71(Page) then
                        Trace.Add('CExpr ERR ' + GetLastErrorText());
                    Page.OK().Invoke();
                end;
        end;
    end;

    [RequestPageHandler]
    procedure H_OpenFiltered(var Page: TestRequestPage "LT RQM Open Filtered")
    begin
        case Mode of
            'OnOpenOpenFiltered':
                begin
                    if not Try72(Page) then
                        Trace.Add('CTx ERR ' + GetLastErrorText());
                    if not Try73(Page) then
                        Trace.Add('CI ERR ' + GetLastErrorText());
                    if not Try74(Page) then
                        Trace.Add('CExpr ERR ' + GetLastErrorText());
                    Page.OK().Invoke();
                end;
        end;
    end;

    [RequestPageHandler]
    procedure H_ViewFiltered(var Page: TestRequestPage "LT RQM View Filtered")
    begin
        case Mode of
            'OnOpenViewFiltered':
                begin
                    if not Try75(Page) then
                        Trace.Add('CTx ERR ' + GetLastErrorText());
                    if not Try76(Page) then
                        Trace.Add('CI ERR ' + GetLastErrorText());
                    if not Try77(Page) then
                        Trace.Add('CExpr ERR ' + GetLastErrorText());
                    Page.OK().Invoke();
                end;
        end;
    end;

    [RequestPageHandler]
    procedure H_Boom(var Page: TestRequestPage "LT RQM Boom")
    begin
        case Mode of
            'EmptyProcedureRaises':
                begin
                    if not Try78(Page) then
                        Trace.Add('CTx ERR ' + GetLastErrorText());
                    if not Try79(Page) then
                        Trace.Add('CBoom ERR ' + GetLastErrorText());
                    if not Try80(Page) then
                        Trace.Add('CTx again ERR ' + GetLastErrorText());
                    if not Try81(Page) then
                        Trace.Add('CSrc ERR ' + GetLastErrorText());
                    Page.OK().Invoke();
                end;
        end;
    end;

    [RequestPageHandler]
    procedure H_BoomRow(var Page: TestRequestPage "LT RQM Boom Row")
    begin
        case Mode of
            'RowProcedureRaises':
                begin
                    if not Try82(Page) then
                        Trace.Add('CTx ERR ' + GetLastErrorText());
                    Page.OK().Invoke();
                end;
        end;
    end;

    [RequestPageHandler]
    procedure H_Layout(var Page: TestRequestPage "LT RQM Layout")
    begin
        case Mode of
            'LayoutReportRead':
                begin
                    if not Try83(Page) then
                        Trace.Add('CTx ERR ' + GetLastErrorText());
                    if not Try84(Page) then
                        Trace.Add('CI ERR ' + GetLastErrorText());
                    if not Try85(Page) then
                        Trace.Add('CExpr ERR ' + GetLastErrorText());
                    Page.Cancel().Invoke();
                end;
            'LayoutRunRequestPage':
                begin
                    if not Try83(Page) then
                        Trace.Add('CTx ERR ' + GetLastErrorText());
                    if not Try84(Page) then
                        Trace.Add('CI ERR ' + GetLastErrorText());
                    if not Try85(Page) then
                        Trace.Add('CExpr ERR ' + GetLastErrorText());
                    Page.OK().Invoke();
                end;
        end;
    end;

    [TryFunction]
    local procedure Try1(var Page: TestRequestPage "LT RQM Empty")
    begin
        Trace.Add('CTx=' + Format(Page.CTx.Value()));
    end;

    [TryFunction]
    local procedure Try2(var Page: TestRequestPage "LT RQM Empty")
    begin
        Trace.Add('COth=' + Format(Page.COth.Value()));
    end;

    [TryFunction]
    local procedure Try3(var Page: TestRequestPage "LT RQM Empty")
    begin
        Trace.Add('CI=' + Format(Page.CI.Value()));
    end;

    [TryFunction]
    local procedure Try4(var Page: TestRequestPage "LT RQM Empty")
    begin
        Trace.Add('CB=' + Format(Page.CB.Value()));
    end;

    [TryFunction]
    local procedure Try5(var Page: TestRequestPage "LT RQM Empty")
    begin
        Trace.Add('CDa=' + Format(Page.CDa.Value()));
    end;

    [TryFunction]
    local procedure Try6(var Page: TestRequestPage "LT RQM Empty")
    begin
        Trace.Add('CDc=' + Format(Page.CDc.Value()));
    end;

    [TryFunction]
    local procedure Try7(var Page: TestRequestPage "LT RQM Empty")
    begin
        Trace.Add('CTm=' + Format(Page.CTm.Value()));
    end;

    [TryFunction]
    local procedure Try8(var Page: TestRequestPage "LT RQM Empty")
    begin
        Trace.Add('CExpr=' + Format(Page.CExpr.Value()));
    end;

    [TryFunction]
    local procedure Try9(var Page: TestRequestPage "LT RQM Empty")
    begin
        Trace.Add('CCat=' + Format(Page.CCat.Value()));
    end;

    [TryFunction]
    local procedure Try10(var Page: TestRequestPage "LT RQM Empty")
    begin
        Trace.Add('CRw=' + Format(Page.CRw.Value()));
    end;

    [TryFunction]
    local procedure Try11(var Page: TestRequestPage "LT RQM Empty")
    begin
        Trace.Add('CRec=' + Format(Page.CRec.Value()));
    end;

    [TryFunction]
    local procedure Try12(var Page: TestRequestPage "LT RQM Empty")
    begin
        Trace.Add('CG=' + Format(Page.CG.Value()));
    end;

    [TryFunction]
    local procedure Try13(var Page: TestRequestPage "LT RQM Empty")
    begin
        Trace.Add('CEn enabled=' + Format(Format(Page.CEn.Enabled(), 0, 9)));
    end;

    [TryFunction]
    local procedure Try14(var Page: TestRequestPage "LT RQM Empty")
    begin
        Trace.Add('CDis enabled=' + Format(Format(Page.CDis.Enabled(), 0, 9)));
    end;

    [TryFunction]
    local procedure Try15(var Page: TestRequestPage "LT RQM Empty")
    begin
        Trace.Add('CEd editable=' + Format(Format(Page.CEd.Editable(), 0, 9)));
    end;

    [TryFunction]
    local procedure Try16(var Page: TestRequestPage "LT RQM Empty")
    begin
        Trace.Add('CVis visible=' + Format(Format(Page.CVis.Visible(), 0, 9)));
    end;

    [TryFunction]
    local procedure Try17(var Page: TestRequestPage "LT RQM Empty")
    begin
        Trace.Add('CHid visible=' + Format(Format(Page.CHid.Visible(), 0, 9)));
    end;

    [TryFunction]
    local procedure Try18(var Page: TestRequestPage "LT RQM Empty")
    begin
        Trace.Add('CEn=' + Format(Page.CEn.Value()));
    end;

    [TryFunction]
    local procedure Try19(var Page: TestRequestPage "LT RQM Empty")
    begin
        Trace.Add('CVis=' + Format(Page.CVis.Value()));
    end;

    [TryFunction]
    local procedure Try20(var Page: TestRequestPage "LT RQM Empty")
    begin
        Trace.Add('CSrc=' + Format(Page.CSrc.Value()));
    end;

    [TryFunction]
    local procedure Try21(var Page: TestRequestPage "LT RQM Empty")
    begin
        Trace.Add('CSrc2=' + Format(Page.CSrc.Value()));
    end;

    [TryFunction]
    local procedure Try22(var Page: TestRequestPage "LT RQM Rows")
    begin
        Trace.Add('CTx=' + Format(Page.CTx.Value()));
    end;

    [TryFunction]
    local procedure Try23(var Page: TestRequestPage "LT RQM Rows")
    begin
        Trace.Add('COth=' + Format(Page.COth.Value()));
    end;

    [TryFunction]
    local procedure Try24(var Page: TestRequestPage "LT RQM Rows")
    begin
        Trace.Add('CI=' + Format(Page.CI.Value()));
    end;

    [TryFunction]
    local procedure Try25(var Page: TestRequestPage "LT RQM Rows")
    begin
        Trace.Add('CB=' + Format(Page.CB.Value()));
    end;

    [TryFunction]
    local procedure Try26(var Page: TestRequestPage "LT RQM Rows")
    begin
        Trace.Add('CDa=' + Format(Page.CDa.Value()));
    end;

    [TryFunction]
    local procedure Try27(var Page: TestRequestPage "LT RQM Rows")
    begin
        Trace.Add('CDc=' + Format(Page.CDc.Value()));
    end;

    [TryFunction]
    local procedure Try28(var Page: TestRequestPage "LT RQM Rows")
    begin
        Trace.Add('CTm=' + Format(Page.CTm.Value()));
    end;

    [TryFunction]
    local procedure Try29(var Page: TestRequestPage "LT RQM Rows")
    begin
        Trace.Add('CExpr=' + Format(Page.CExpr.Value()));
    end;

    [TryFunction]
    local procedure Try30(var Page: TestRequestPage "LT RQM Rows")
    begin
        Trace.Add('CCat=' + Format(Page.CCat.Value()));
    end;

    [TryFunction]
    local procedure Try31(var Page: TestRequestPage "LT RQM Rows")
    begin
        Trace.Add('CRw=' + Format(Page.CRw.Value()));
    end;

    [TryFunction]
    local procedure Try32(var Page: TestRequestPage "LT RQM Rows")
    begin
        Trace.Add('CRec=' + Format(Page.CRec.Value()));
    end;

    [TryFunction]
    local procedure Try33(var Page: TestRequestPage "LT RQM Rows")
    begin
        Trace.Add('CSrc=' + Format(Page.CSrc.Value()));
    end;

    [TryFunction]
    local procedure Try34(var Page: TestRequestPage "LT RQM Rows")
    begin
        Trace.Add('asInt CI=' + Format(Page.CI.AsInteger()));
    end;

    [TryFunction]
    local procedure Try35(var Page: TestRequestPage "LT RQM Rows")
    begin
        Trace.Add('asInt CExpr=' + Format(Page.CExpr.AsInteger()));
    end;

    [TryFunction]
    local procedure Try36(var Page: TestRequestPage "LT RQM Rows")
    begin
        Trace.Add('asBool CB=' + Format(Format(Page.CB.AsBoolean(), 0, 9)));
    end;

    [TryFunction]
    local procedure Try37(var Page: TestRequestPage "LT RQM Rows")
    begin
        Trace.Add('asDate CDa=' + Format(Format(Page.CDa.AsDate(), 0, 9)));
    end;

    [TryFunction]
    local procedure Try38(var Page: TestRequestPage "LT RQM Rows")
    begin
        Trace.Add('asDec CDc=' + Format(Format(Page.CDc.AsDecimal(), 0, 9)));
    end;

    [TryFunction]
    local procedure Try39(var Page: TestRequestPage "LT RQM Rows")
    begin
        Trace.Add('asTime CTm=' + Format(Format(Page.CTm.AsTime(), 0, 9)));
    end;

    [TryFunction]
    local procedure Try40(var Page: TestRequestPage "LT RQM Rows")
    begin
        Page.CI.AssertEquals(5);
        Trace.Add('equals CI 5 ok');
    end;

    [TryFunction]
    local procedure Try41(var Page: TestRequestPage "LT RQM Rows")
    begin
        Page.CI.AssertEquals('');
        Trace.Add('equals CI blank ok');
    end;

    [TryFunction]
    local procedure Try42(var Page: TestRequestPage "LT RQM Rows")
    begin
        Page.CI.AssertEquals(0);
        Trace.Add('equals CI 0 ok');
    end;

    [TryFunction]
    local procedure Try43(var Page: TestRequestPage "LT RQM Rows")
    begin
        Page.CTx.AssertEquals('o0');
        Trace.Add('equals CTx o0 ok');
    end;

    [TryFunction]
    local procedure Try44(var Page: TestRequestPage "LT RQM Rows")
    begin
        Page.CTx.AssertEquals('');
        Trace.Add('equals CTx blank ok');
    end;

    [TryFunction]
    local procedure Try45(var Page: TestRequestPage "LT RQM Rows")
    begin
        Page.CB.AssertEquals(true);
        Trace.Add('equals CB true ok');
    end;

    [TryFunction]
    local procedure Try46(var Page: TestRequestPage "LT RQM Rows")
    begin
        Page.CDa.AssertEquals(20260105D);
        Trace.Add('equals CDa ok');
    end;

    [TryFunction]
    local procedure Try47(var Page: TestRequestPage "LT RQM Rows")
    begin
        Trace.Add('CEn enabled=' + Format(Format(Page.CEn.Enabled(), 0, 9)));
    end;

    [TryFunction]
    local procedure Try48(var Page: TestRequestPage "LT RQM Rows")
    begin
        Trace.Add('CDis enabled=' + Format(Format(Page.CDis.Enabled(), 0, 9)));
    end;

    [TryFunction]
    local procedure Try49(var Page: TestRequestPage "LT RQM Rows")
    begin
        Trace.Add('CEd editable=' + Format(Format(Page.CEd.Editable(), 0, 9)));
    end;

    [TryFunction]
    local procedure Try50(var Page: TestRequestPage "LT RQM Rows")
    begin
        Trace.Add('CVis visible=' + Format(Format(Page.CVis.Visible(), 0, 9)));
    end;

    [TryFunction]
    local procedure Try51(var Page: TestRequestPage "LT RQM Rows")
    begin
        Trace.Add('CHid visible=' + Format(Format(Page.CHid.Visible(), 0, 9)));
    end;

    [TryFunction]
    local procedure Try52(var Page: TestRequestPage "LT RQM Rows")
    begin
        Trace.Add('CEn=' + Format(Page.CEn.Value()));
    end;

    [TryFunction]
    local procedure Try53(var Page: TestRequestPage "LT RQM Rows")
    begin
        Trace.Add('CVis=' + Format(Page.CVis.Value()));
    end;

    [TryFunction]
    local procedure Try54(var Page: TestRequestPage "LT RQM Rows")
    begin
        Page.CDel.AssistEdit();
        Trace.Add('AssistEdit CDel ok');
    end;

    [TryFunction]
    local procedure Try55(var Page: TestRequestPage "LT RQM Rows")
    begin
        Page.CDelU.AssistEdit();
        Trace.Add('AssistEdit CDelU ok');
    end;

    [TryFunction]
    local procedure Try56(var Page: TestRequestPage "LT RQM Rows")
    begin
        Page.CFil.AssistEdit();
        Trace.Add('AssistEdit CFil ok');
    end;

    [TryFunction]
    local procedure Try57(var Page: TestRequestPage "LT RQM Rows")
    begin
        Page.CFilU.AssistEdit();
        Trace.Add('AssistEdit CFilU ok');
    end;

    [TryFunction]
    local procedure Try58(var Page: TestRequestPage "LT RQM Rows")
    begin
        Page.CRejDel.SetValue('x');
        Trace.Add('set CRejDel ok');
    end;

    [TryFunction]
    local procedure Try59(var Page: TestRequestPage "LT RQM Rows")
    begin
        Page.CRejFil.SetValue('x');
        Trace.Add('set CRejFil ok');
    end;

    [TryFunction]
    local procedure Try60(var Page: TestRequestPage "LT RQM Rows")
    begin
        Page.CRejIns.SetValue('x');
        Trace.Add('set CRejIns ok');
    end;

    [TryFunction]
    local procedure Try61(var Page: TestRequestPage "LT RQM Stored")
    begin
        Trace.Add('CTx=' + Format(Page.CTx.Value()));
    end;

    [TryFunction]
    local procedure Try62(var Page: TestRequestPage "LT RQM Stored")
    begin
        Page.CDel.AssistEdit();
        Trace.Add('AssistEdit CDel ok');
    end;

    [TryFunction]
    local procedure Try63(var Page: TestRequestPage "LT RQM Stored")
    begin
        Trace.Add('CI=' + Format(Page.CI.Value()));
    end;

    [TryFunction]
    local procedure Try64(var Page: TestRequestPage "LT RQM Stored")
    begin
        Trace.Add('CExpr=' + Format(Page.CExpr.Value()));
    end;

    [TryFunction]
    local procedure Try65(var Page: TestRequestPage "LT RQM Stored")
    begin
        Trace.Add('CRec=' + Format(Page.CRec.Value()));
    end;

    [TryFunction]
    local procedure Try66(var Page: TestRequestPage "LT RQM Stored")
    begin
        Page.CFilU.AssistEdit();
        Trace.Add('AssistEdit CFilU ok');
    end;

    [TryFunction]
    local procedure Try67(var Page: TestRequestPage "LT RQM Stored")
    begin
        Page.CRejDel.SetValue('x');
        Trace.Add('set CRejDel ok');
    end;

    [TryFunction]
    local procedure Try68(var Page: TestRequestPage "LT RQM Stored")
    begin
        Page.CRejFil.SetValue('x');
        Trace.Add('set CRejFil ok');
    end;

    [TryFunction]
    local procedure Try69(var Page: TestRequestPage "LT RQM Open Deleted")
    begin
        Trace.Add('CTx=' + Format(Page.CTx.Value()));
    end;

    [TryFunction]
    local procedure Try70(var Page: TestRequestPage "LT RQM Open Deleted")
    begin
        Trace.Add('CI=' + Format(Page.CI.Value()));
    end;

    [TryFunction]
    local procedure Try71(var Page: TestRequestPage "LT RQM Open Deleted")
    begin
        Trace.Add('CExpr=' + Format(Page.CExpr.Value()));
    end;

    [TryFunction]
    local procedure Try72(var Page: TestRequestPage "LT RQM Open Filtered")
    begin
        Trace.Add('CTx=' + Format(Page.CTx.Value()));
    end;

    [TryFunction]
    local procedure Try73(var Page: TestRequestPage "LT RQM Open Filtered")
    begin
        Trace.Add('CI=' + Format(Page.CI.Value()));
    end;

    [TryFunction]
    local procedure Try74(var Page: TestRequestPage "LT RQM Open Filtered")
    begin
        Trace.Add('CExpr=' + Format(Page.CExpr.Value()));
    end;

    [TryFunction]
    local procedure Try75(var Page: TestRequestPage "LT RQM View Filtered")
    begin
        Trace.Add('CTx=' + Format(Page.CTx.Value()));
    end;

    [TryFunction]
    local procedure Try76(var Page: TestRequestPage "LT RQM View Filtered")
    begin
        Trace.Add('CI=' + Format(Page.CI.Value()));
    end;

    [TryFunction]
    local procedure Try77(var Page: TestRequestPage "LT RQM View Filtered")
    begin
        Trace.Add('CExpr=' + Format(Page.CExpr.Value()));
    end;

    [TryFunction]
    local procedure Try78(var Page: TestRequestPage "LT RQM Boom")
    begin
        Trace.Add('CTx=' + Format(Page.CTx.Value()));
    end;

    [TryFunction]
    local procedure Try79(var Page: TestRequestPage "LT RQM Boom")
    begin
        Trace.Add('CBoom=' + Format(Page.CBoom.Value()));
    end;

    [TryFunction]
    local procedure Try80(var Page: TestRequestPage "LT RQM Boom")
    begin
        Trace.Add('CTx again=' + Format(Page.CTx.Value()));
    end;

    [TryFunction]
    local procedure Try81(var Page: TestRequestPage "LT RQM Boom")
    begin
        Trace.Add('CSrc=' + Format(Page.CSrc.Value()));
    end;

    [TryFunction]
    local procedure Try82(var Page: TestRequestPage "LT RQM Boom Row")
    begin
        Trace.Add('CTx=' + Format(Page.CTx.Value()));
    end;

    [TryFunction]
    local procedure Try83(var Page: TestRequestPage "LT RQM Layout")
    begin
        Trace.Add('CTx=' + Format(Page.CTx.Value()));
    end;

    [TryFunction]
    local procedure Try84(var Page: TestRequestPage "LT RQM Layout")
    begin
        Trace.Add('CI=' + Format(Page.CI.Value()));
    end;

    [TryFunction]
    local procedure Try85(var Page: TestRequestPage "LT RQM Layout")
    begin
        Trace.Add('CExpr=' + Format(Page.CExpr.Value()));
    end;

    local procedure Options(Parameters: Text): Text
    var
        P1: Integer;
        P2: Integer;
    begin
        P1 := StrPos(Parameters, '<Options>');
        P2 := StrPos(Parameters, '</Options>');
        if (P1 = 0) or (P2 = 0) then
            exit('none');
        exit(DelChr(CopyStr(Parameters, P1 + 9, P2 - P1 - 9), '=', '\'));
    end;

    local procedure AssertTrace(Expected: Text)
    var
        Actual: Text;
    begin
        Actual := Trace.Joined();
        if Actual <> Expected then
            Error('expected <%1>, got <%2>', Expected, Actual);
    end;
}
