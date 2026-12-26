// Probe (al-runner issue 11500): the request page matrix, which variable or field a name binds.
// Scope: in-scope
// Fixtures used: SH Trace (codeunit 53001); own objects 94340 - 94375
// BC versions: 27, 28, 29

report 94340 "LT RQM Names"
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
                field(CN3; N3)
                {
                    ApplicationArea = All;
                }
                field(CC3; N3 + '!')
                {
                    ApplicationArea = All;
                }
                field(CFG; NFG)
                {
                    ApplicationArea = All;
                }
                field(CCFG; NFG + '!')
                {
                    ApplicationArea = All;
                }
                field(CRG; NRG)
                {
                    ApplicationArea = All;
                }
                field(CCRG; NRG + '!')
                {
                    ApplicationArea = All;
                }
                field(CFR; NFR)
                {
                    ApplicationArea = All;
                }
                field(CCFR; NFR + '!')
                {
                    ApplicationArea = All;
                }
            }
        }

        var
            Dummy: Text;
            N3: Text;
            NRG: Text;
            NFR: Text;
            P1: Boolean;
            P2: Boolean;
            P3: Boolean;
            R1: Boolean;
            S1: Boolean;
            V1: Boolean;
            V2: Boolean;
            V3: Boolean;

        trigger OnOpenPage()
        begin
            Rec.Init();
            Rec.PK := 'A';
            Rec.N3 := 'f3';
            Rec.NFG := 'ffg';
            Rec.NFR := 'ffr';
            Rec.P1 := true;
            Rec.P2 := true;
            Rec.P3 := false;
            Rec.Q1 := true;
            Rec.S1 := true;
            Rec.V1 := true;
            Rec.V2 := true;
            Rec.V3 := false;
            Rec.Insert();
            NRG := 'prg';
            R1 := true;
            Dummy := 'd';
        end;

        trigger OnQueryClosePage(CloseAction: Action): Boolean
        var
            Trace: Codeunit "SH Trace";
        begin
            Trace.Add('rp n3=' + N3 + ' nfg=' + NFG + ' nrg=' + NRG + ' nfr=' + NFR);
            exit(true);
        end;
    }

    trigger OnInitReport()
    begin
        this.N3 := 'g3';
        this.NFG := 'gfg';
        this.NRG := 'grg';
        this.P2 := true;
        this.P3 := true;
        this.V2 := true;
        this.V3 := true;
    end;

    trigger OnPreReport()
    var
        Trace: Codeunit "SH Trace";
    begin
        Trace.Add('run n3=' + N3 + ' nfg=' + NFG + ' nrg=' + NRG);
        Trace.Add('this n3=' + this.N3 + ' nfg=' + this.NFG + ' nrg=' + this.NRG);
    end;

    var
        N3: Text;
        NFG: Text;
        NRG: Text;
        P1: Boolean;
        P2: Boolean;
        P3: Boolean;
        Q1: Boolean;
        R1: Boolean;
        V1: Boolean;
        V2: Boolean;
        V3: Boolean;
}

report 94370 "LT RQM Init Name"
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
            }
        }

        var
            Tx: Text;
    }

    trigger OnInitReport()
    begin
        N3 := 'x';
    end;

    var
        N3: Text;
}

report 94341 "LT RQM Ext Names"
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
                field(Own; Own)
                {
                    ApplicationArea = All;
                }
            }
        }

        var
            Own: Text;

        protected var
            E3: Text;
            EFR: Text;
            ERG: Text;

        trigger OnOpenPage()
        begin
            Rec.Init();
            Rec.PK := 'A';
            Rec.E3 := 'f3';
            Rec.EFG := 'ffg';
            Rec.EFR := 'ffr';
            Rec.Insert();
            ERG := 'prg';
            Own := 'own';
        end;

        trigger OnQueryClosePage(CloseAction: Action): Boolean
        var
            Trace: Codeunit "SH Trace";
        begin
            Trace.Add('base e3=' + E3 + ' efg=' + EFG + ' efr=' + EFR + ' erg=' + ERG);
            exit(true);
        end;
    }

    trigger OnInitReport()
    begin
        this.E3 := 'g3';
        this.EFG := 'gfg';
        this.ERG := 'grg';
    end;

    trigger OnPreReport()
    var
        Trace: Codeunit "SH Trace";
    begin
        Trace.Add('run e3=' + E3 + ' efg=' + EFG + ' erg=' + ERG);
        Trace.Add('this e3=' + this.E3 + ' efg=' + this.EFG + ' erg=' + this.ERG);
    end;

    protected var
        E3: Text;
        EFG: Text;
        ERG: Text;
}

reportextension 94340 "LT RQM Ext Names X" extends "LT RQM Ext Names"
{
    requestpage
    {
        layout
        {
            addlast(Content)
            {
                field(X3; E3)
                {
                    ApplicationArea = All;
                }
                field(CX3; E3 + '!')
                {
                    ApplicationArea = All;
                }
                field(XFG; EFG)
                {
                    ApplicationArea = All;
                }
                field(CXFG; EFG + '!')
                {
                    ApplicationArea = All;
                }
                field(XFR; EFR)
                {
                    ApplicationArea = All;
                }
                field(CXFR; EFR + '!')
                {
                    ApplicationArea = All;
                }
                field(XRG; ERG)
                {
                    ApplicationArea = All;
                }
                field(CXRG; ERG + '!')
                {
                    ApplicationArea = All;
                }
            }
        }

        trigger OnClosePage()
        var
            Trace: Codeunit "SH Trace";
        begin
            Trace.Add('ext e3=' + E3 + ' efg=' + EFG + ' efr=' + EFR + ' erg=' + ERG);
        end;
    }
}

report 94371 "LT RQM Prop F"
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
                field(CEn; Dummy)
                {
                    ApplicationArea = All;
                    Enabled = P1;
                }
                field(CVi; Dummy)
                {
                    ApplicationArea = All;
                    Visible = not P1;
                }
            }
        }

        var
            Dummy: Text;

        trigger OnOpenPage()
        begin
            Rec.Init();
            Rec.PK := 'A';
            Rec.P1 := true;
            Rec.Insert();
            Dummy := 'd';
        end;
    }
}

report 94372 "LT RQM Prop FR"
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
                field(CEn; Dummy)
                {
                    ApplicationArea = All;
                    Enabled = P1;
                }
                field(CVi; Dummy)
                {
                    ApplicationArea = All;
                    Visible = not P1;
                }
            }
        }

        var
            Dummy: Text;
            P1: Boolean;

        trigger OnOpenPage()
        begin
            Rec.Init();
            Rec.PK := 'A';
            Rec.P1 := true;
            Rec.Insert();
            Dummy := 'd';
        end;
    }
}

report 94373 "LT RQM Prop FG"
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
                field(CEn; Dummy)
                {
                    ApplicationArea = All;
                    Enabled = P1;
                }
                field(CVi; Dummy)
                {
                    ApplicationArea = All;
                    Visible = not P1;
                }
            }
        }

        var
            Dummy: Text;

        trigger OnOpenPage()
        begin
            Rec.Init();
            Rec.PK := 'A';
            Rec.P1 := true;
            Rec.Insert();
            Dummy := 'd';
        end;
    }

    var
        P1: Boolean;
}

report 94374 "LT RQM Prop FRG"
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
                field(CEn; Dummy)
                {
                    ApplicationArea = All;
                    Enabled = P1;
                }
                field(CVi; Dummy)
                {
                    ApplicationArea = All;
                    Visible = not P1;
                }
            }
        }

        var
            Dummy: Text;
            P1: Boolean;

        trigger OnOpenPage()
        begin
            Rec.Init();
            Rec.PK := 'A';
            Rec.P1 := true;
            Rec.Insert();
            Dummy := 'd';
        end;
    }

    var
        P1: Boolean;
}

report 94375 "LT RQM Prop RG"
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
                field(CEn; Dummy)
                {
                    ApplicationArea = All;
                    Enabled = R1;
                }
                field(CVi; Dummy)
                {
                    ApplicationArea = All;
                    Visible = not R1;
                }
            }
        }

        var
            Dummy: Text;
            R1: Boolean;

        trigger OnOpenPage()
        begin
            Rec.Init();
            Rec.PK := 'A';
            Rec.P1 := true;
            Rec.Insert();
            Dummy := 'd';
            R1 := true;
        end;
    }

    var
        R1: Boolean;
}

codeunit 94340 "LT RQM Name Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Trace: Codeunit "SH Trace";
        Mode: Text;
        Opens: Integer;

    [Test]
    procedure ReportTriggerNameOfRequestPageField()
    begin
        Trace.Reset();
        Mode := 'ReportTriggerNameOfRequestPageField';
        Opens := 0;
        asserterror Report.Run(Report::"LT RQM Init Name");
        Trace.Add('error=' + GetLastErrorText());
        AssertTrace('error=You cannot call the RequestPage from the OnInitReport Trigger in Report ID "94370" because the RequestPage is not yet initialized.;');
    end;

    [Test]
    [HandlerFunctions('H_Names')]
    procedure NamesBareAndComputed()
    begin
        Trace.Reset();
        Mode := 'NamesBareAndComputed';
        Opens := 0;
        Report.Run(Report::"LT RQM Names");
        AssertTrace('CN3=f3;CC3=f3!;CFG=ffg;CCFG=ffg!;CRG=prg;CCRG=prg!;CFR=ffr;CCFR=ffr!;rp n3=f3 nfg=ffg nrg=prg nfr=ffr;run n3=f3 nfg=ffg nrg=grg;this n3=g3 nfg=gfg nrg=grg;');
    end;

    [Test]
    [HandlerFunctions('H_PropF')]
    procedure NamesEnabledF()
    begin
        Trace.Reset();
        Mode := 'NamesEnabledF';
        Opens := 0;
        asserterror Report.Run(Report::"LT RQM Prop F");
        Trace.Add('error=' + GetLastErrorText());
        AssertTrace('error=The identifier ''P1'' could not be found.;');
    end;

    [Test]
    [HandlerFunctions('H_PropF')]
    procedure NamesHiddenF()
    begin
        Trace.Reset();
        Mode := 'NamesHiddenF';
        Opens := 0;
        asserterror Report.Run(Report::"LT RQM Prop F");
        Trace.Add('error=' + GetLastErrorText());
        AssertTrace('error=The identifier ''P1'' could not be found.;');
    end;

    [Test]
    [HandlerFunctions('H_PropFR')]
    procedure NamesEnabledFR()
    begin
        Trace.Reset();
        Mode := 'NamesEnabledFR';
        Opens := 0;
        asserterror Report.Run(Report::"LT RQM Prop FR");
        Trace.Add('error=' + GetLastErrorText());
        AssertTrace('error=The identifier ''P1'' could not be found.;');
    end;

    [Test]
    [HandlerFunctions('H_PropFR')]
    procedure NamesHiddenFR()
    begin
        Trace.Reset();
        Mode := 'NamesHiddenFR';
        Opens := 0;
        asserterror Report.Run(Report::"LT RQM Prop FR");
        Trace.Add('error=' + GetLastErrorText());
        AssertTrace('error=The identifier ''P1'' could not be found.;');
    end;

    [Test]
    [HandlerFunctions('H_PropFG')]
    procedure NamesEnabledFG()
    begin
        Trace.Reset();
        Mode := 'NamesEnabledFG';
        Opens := 0;
        asserterror Report.Run(Report::"LT RQM Prop FG");
        Trace.Add('error=' + GetLastErrorText());
        AssertTrace('error=The identifier ''P1'' could not be found.;');
    end;

    [Test]
    [HandlerFunctions('H_PropFG')]
    procedure NamesHiddenFG()
    begin
        Trace.Reset();
        Mode := 'NamesHiddenFG';
        Opens := 0;
        asserterror Report.Run(Report::"LT RQM Prop FG");
        Trace.Add('error=' + GetLastErrorText());
        AssertTrace('error=The identifier ''P1'' could not be found.;');
    end;

    [Test]
    [HandlerFunctions('H_PropFRG')]
    procedure NamesEnabledFRG()
    begin
        Trace.Reset();
        Mode := 'NamesEnabledFRG';
        Opens := 0;
        asserterror Report.Run(Report::"LT RQM Prop FRG");
        Trace.Add('error=' + GetLastErrorText());
        AssertTrace('error=The identifier ''P1'' could not be found.;');
    end;

    [Test]
    [HandlerFunctions('H_PropFRG')]
    procedure NamesHiddenFRG()
    begin
        Trace.Reset();
        Mode := 'NamesHiddenFRG';
        Opens := 0;
        asserterror Report.Run(Report::"LT RQM Prop FRG");
        Trace.Add('error=' + GetLastErrorText());
        AssertTrace('error=The identifier ''P1'' could not be found.;');
    end;

    [Test]
    [HandlerFunctions('H_PropRG')]
    procedure NamesEnabledRG()
    begin
        Trace.Reset();
        Mode := 'NamesEnabledRG';
        Opens := 0;
        Report.Run(Report::"LT RQM Prop RG");
        AssertTrace('CEn enabled=true;');
    end;

    [Test]
    [HandlerFunctions('H_PropRG')]
    procedure NamesHiddenRG()
    begin
        Trace.Reset();
        Mode := 'NamesHiddenRG';
        Opens := 0;
        Report.Run(Report::"LT RQM Prop RG");
        AssertTrace('CVi visible=false;');
    end;

    [Test]
    [HandlerFunctions('H_Names')]
    procedure NamesWriteCN3()
    begin
        Trace.Reset();
        Mode := 'NamesWriteCN3';
        Opens := 0;
        Report.Run(Report::"LT RQM Names");
        AssertTrace('set CN3 ok;CN3=set;CC3=f3!;rp n3=set nfg=ffg nrg=prg nfr=ffr;run n3=set nfg=ffg nrg=grg;this n3=g3 nfg=gfg nrg=grg;');
    end;

    [Test]
    [HandlerFunctions('H_Names')]
    procedure NamesWriteCFG()
    begin
        Trace.Reset();
        Mode := 'NamesWriteCFG';
        Opens := 0;
        Report.Run(Report::"LT RQM Names");
        AssertTrace('set CFG ok;CFG=set;CCFG=ffg!;rp n3=f3 nfg=set nrg=prg nfr=ffr;run n3=f3 nfg=set nrg=grg;this n3=g3 nfg=gfg nrg=grg;');
    end;

    [Test]
    [HandlerFunctions('H_Names')]
    procedure NamesWriteCRG()
    begin
        Trace.Reset();
        Mode := 'NamesWriteCRG';
        Opens := 0;
        Report.Run(Report::"LT RQM Names");
        AssertTrace('set CRG ok;CRG=set;CCRG=set!;rp n3=f3 nfg=ffg nrg=set nfr=ffr;run n3=f3 nfg=ffg nrg=grg;this n3=g3 nfg=gfg nrg=grg;');
    end;

    [Test]
    [HandlerFunctions('H_Names')]
    procedure NamesWriteCFR()
    begin
        Trace.Reset();
        Mode := 'NamesWriteCFR';
        Opens := 0;
        Report.Run(Report::"LT RQM Names");
        AssertTrace('set CFR ok;CFR=set;CCFR=ffr!;rp n3=f3 nfg=ffg nrg=prg nfr=set;run n3=f3 nfg=ffg nrg=grg;this n3=g3 nfg=gfg nrg=grg;');
    end;

    [Test]
    [HandlerFunctions('H_ExtNames')]
    procedure ExtNamesRead()
    begin
        Trace.Reset();
        Mode := 'ExtNamesRead';
        Opens := 0;
        Report.Run(Report::"LT RQM Ext Names");
        AssertTrace('X3=;CX3=!;XFG=gfg;CXFG=gfg!;XFR=;CXFR=!;XRG=prg;CXRG=prg!;base e3=f3 efg=ffg efr=ffr erg=prg;ext e3= efg=gfg efr= erg=prg;run e3=f3 efg=ffg erg=grg;this e3=g3 efg=gfg erg=grg;');
    end;

    [Test]
    [HandlerFunctions('H_ExtNames')]
    procedure ExtNamesWriteX3()
    begin
        Trace.Reset();
        Mode := 'ExtNamesWriteX3';
        Opens := 0;
        Report.Run(Report::"LT RQM Ext Names");
        AssertTrace('set X3 ok;X3=set;CX3=set!;base e3=f3 efg=ffg efr=ffr erg=prg;ext e3=set efg=gfg efr= erg=prg;run e3=f3 efg=ffg erg=grg;this e3=g3 efg=gfg erg=grg;');
    end;

    [Test]
    [HandlerFunctions('H_ExtNames')]
    procedure ExtNamesWriteXFG()
    begin
        Trace.Reset();
        Mode := 'ExtNamesWriteXFG';
        Opens := 0;
        Report.Run(Report::"LT RQM Ext Names");
        AssertTrace('set XFG ok;XFG=set;CXFG=set!;base e3=f3 efg=ffg efr=ffr erg=prg;ext e3= efg=set efr= erg=prg;run e3=f3 efg=ffg erg=grg;this e3=g3 efg=set erg=grg;');
    end;

    [Test]
    [HandlerFunctions('H_ExtNames')]
    procedure ExtNamesWriteXFR()
    begin
        Trace.Reset();
        Mode := 'ExtNamesWriteXFR';
        Opens := 0;
        Report.Run(Report::"LT RQM Ext Names");
        AssertTrace('set XFR ok;XFR=set;CXFR=set!;base e3=f3 efg=ffg efr=ffr erg=prg;ext e3= efg=gfg efr=set erg=prg;run e3=f3 efg=ffg erg=grg;this e3=g3 efg=gfg erg=grg;');
    end;

    [Test]
    [HandlerFunctions('H_ExtNames')]
    procedure ExtNamesWriteXRG()
    begin
        Trace.Reset();
        Mode := 'ExtNamesWriteXRG';
        Opens := 0;
        Report.Run(Report::"LT RQM Ext Names");
        AssertTrace('set XRG ok;XRG=set;CXRG=set!;base e3=f3 efg=ffg efr=ffr erg=set;ext e3= efg=gfg efr= erg=set;run e3=f3 efg=ffg erg=grg;this e3=g3 efg=gfg erg=grg;');
    end;

    [RequestPageHandler]
    procedure H_Names(var Page: TestRequestPage "LT RQM Names")
    begin
        case Mode of
            'NamesBareAndComputed':
                begin
                    if not Try1(Page) then
                        Trace.Add('CN3 ERR ' + GetLastErrorText());
                    if not Try2(Page) then
                        Trace.Add('CC3 ERR ' + GetLastErrorText());
                    if not Try3(Page) then
                        Trace.Add('CFG ERR ' + GetLastErrorText());
                    if not Try4(Page) then
                        Trace.Add('CCFG ERR ' + GetLastErrorText());
                    if not Try5(Page) then
                        Trace.Add('CRG ERR ' + GetLastErrorText());
                    if not Try6(Page) then
                        Trace.Add('CCRG ERR ' + GetLastErrorText());
                    if not Try7(Page) then
                        Trace.Add('CFR ERR ' + GetLastErrorText());
                    if not Try8(Page) then
                        Trace.Add('CCFR ERR ' + GetLastErrorText());
                    Page.OK().Invoke();
                end;
            'NamesWriteCN3':
                begin
                    if not Try19(Page) then
                        Trace.Add('set CN3 ERR ' + GetLastErrorText());
                    if not Try1(Page) then
                        Trace.Add('CN3 ERR ' + GetLastErrorText());
                    if not Try2(Page) then
                        Trace.Add('CC3 ERR ' + GetLastErrorText());
                    Page.OK().Invoke();
                end;
            'NamesWriteCFG':
                begin
                    if not Try20(Page) then
                        Trace.Add('set CFG ERR ' + GetLastErrorText());
                    if not Try3(Page) then
                        Trace.Add('CFG ERR ' + GetLastErrorText());
                    if not Try4(Page) then
                        Trace.Add('CCFG ERR ' + GetLastErrorText());
                    Page.OK().Invoke();
                end;
            'NamesWriteCRG':
                begin
                    if not Try21(Page) then
                        Trace.Add('set CRG ERR ' + GetLastErrorText());
                    if not Try5(Page) then
                        Trace.Add('CRG ERR ' + GetLastErrorText());
                    if not Try6(Page) then
                        Trace.Add('CCRG ERR ' + GetLastErrorText());
                    Page.OK().Invoke();
                end;
            'NamesWriteCFR':
                begin
                    if not Try22(Page) then
                        Trace.Add('set CFR ERR ' + GetLastErrorText());
                    if not Try7(Page) then
                        Trace.Add('CFR ERR ' + GetLastErrorText());
                    if not Try8(Page) then
                        Trace.Add('CCFR ERR ' + GetLastErrorText());
                    Page.OK().Invoke();
                end;
        end;
    end;

    [RequestPageHandler]
    procedure H_PropF(var Page: TestRequestPage "LT RQM Prop F")
    begin
        case Mode of
            'NamesEnabledF':
                begin
                    if not Try9(Page) then
                        Trace.Add('CEn enabled ERR ' + GetLastErrorText());
                    Page.OK().Invoke();
                end;
            'NamesHiddenF':
                begin
                    if not Try10(Page) then
                        Trace.Add('CVi visible ERR ' + GetLastErrorText());
                    Page.OK().Invoke();
                end;
        end;
    end;

    [RequestPageHandler]
    procedure H_PropFR(var Page: TestRequestPage "LT RQM Prop FR")
    begin
        case Mode of
            'NamesEnabledFR':
                begin
                    if not Try11(Page) then
                        Trace.Add('CEn enabled ERR ' + GetLastErrorText());
                    Page.OK().Invoke();
                end;
            'NamesHiddenFR':
                begin
                    if not Try12(Page) then
                        Trace.Add('CVi visible ERR ' + GetLastErrorText());
                    Page.OK().Invoke();
                end;
        end;
    end;

    [RequestPageHandler]
    procedure H_PropFG(var Page: TestRequestPage "LT RQM Prop FG")
    begin
        case Mode of
            'NamesEnabledFG':
                begin
                    if not Try13(Page) then
                        Trace.Add('CEn enabled ERR ' + GetLastErrorText());
                    Page.OK().Invoke();
                end;
            'NamesHiddenFG':
                begin
                    if not Try14(Page) then
                        Trace.Add('CVi visible ERR ' + GetLastErrorText());
                    Page.OK().Invoke();
                end;
        end;
    end;

    [RequestPageHandler]
    procedure H_PropFRG(var Page: TestRequestPage "LT RQM Prop FRG")
    begin
        case Mode of
            'NamesEnabledFRG':
                begin
                    if not Try15(Page) then
                        Trace.Add('CEn enabled ERR ' + GetLastErrorText());
                    Page.OK().Invoke();
                end;
            'NamesHiddenFRG':
                begin
                    if not Try16(Page) then
                        Trace.Add('CVi visible ERR ' + GetLastErrorText());
                    Page.OK().Invoke();
                end;
        end;
    end;

    [RequestPageHandler]
    procedure H_PropRG(var Page: TestRequestPage "LT RQM Prop RG")
    begin
        case Mode of
            'NamesEnabledRG':
                begin
                    if not Try17(Page) then
                        Trace.Add('CEn enabled ERR ' + GetLastErrorText());
                    Page.OK().Invoke();
                end;
            'NamesHiddenRG':
                begin
                    if not Try18(Page) then
                        Trace.Add('CVi visible ERR ' + GetLastErrorText());
                    Page.OK().Invoke();
                end;
        end;
    end;

    [RequestPageHandler]
    procedure H_ExtNames(var Page: TestRequestPage "LT RQM Ext Names")
    begin
        case Mode of
            'ExtNamesRead':
                begin
                    if not Try23(Page) then
                        Trace.Add('X3 ERR ' + GetLastErrorText());
                    if not Try24(Page) then
                        Trace.Add('CX3 ERR ' + GetLastErrorText());
                    if not Try25(Page) then
                        Trace.Add('XFG ERR ' + GetLastErrorText());
                    if not Try26(Page) then
                        Trace.Add('CXFG ERR ' + GetLastErrorText());
                    if not Try27(Page) then
                        Trace.Add('XFR ERR ' + GetLastErrorText());
                    if not Try28(Page) then
                        Trace.Add('CXFR ERR ' + GetLastErrorText());
                    if not Try29(Page) then
                        Trace.Add('XRG ERR ' + GetLastErrorText());
                    if not Try30(Page) then
                        Trace.Add('CXRG ERR ' + GetLastErrorText());
                    Page.OK().Invoke();
                end;
            'ExtNamesWriteX3':
                begin
                    if not Try31(Page) then
                        Trace.Add('set X3 ERR ' + GetLastErrorText());
                    if not Try23(Page) then
                        Trace.Add('X3 ERR ' + GetLastErrorText());
                    if not Try24(Page) then
                        Trace.Add('CX3 ERR ' + GetLastErrorText());
                    Page.OK().Invoke();
                end;
            'ExtNamesWriteXFG':
                begin
                    if not Try32(Page) then
                        Trace.Add('set XFG ERR ' + GetLastErrorText());
                    if not Try25(Page) then
                        Trace.Add('XFG ERR ' + GetLastErrorText());
                    if not Try26(Page) then
                        Trace.Add('CXFG ERR ' + GetLastErrorText());
                    Page.OK().Invoke();
                end;
            'ExtNamesWriteXFR':
                begin
                    if not Try33(Page) then
                        Trace.Add('set XFR ERR ' + GetLastErrorText());
                    if not Try27(Page) then
                        Trace.Add('XFR ERR ' + GetLastErrorText());
                    if not Try28(Page) then
                        Trace.Add('CXFR ERR ' + GetLastErrorText());
                    Page.OK().Invoke();
                end;
            'ExtNamesWriteXRG':
                begin
                    if not Try34(Page) then
                        Trace.Add('set XRG ERR ' + GetLastErrorText());
                    if not Try29(Page) then
                        Trace.Add('XRG ERR ' + GetLastErrorText());
                    if not Try30(Page) then
                        Trace.Add('CXRG ERR ' + GetLastErrorText());
                    Page.OK().Invoke();
                end;
        end;
    end;

    [TryFunction]
    local procedure Try1(var Page: TestRequestPage "LT RQM Names")
    begin
        Trace.Add('CN3=' + Format(Page.CN3.Value()));
    end;

    [TryFunction]
    local procedure Try2(var Page: TestRequestPage "LT RQM Names")
    begin
        Trace.Add('CC3=' + Format(Page.CC3.Value()));
    end;

    [TryFunction]
    local procedure Try3(var Page: TestRequestPage "LT RQM Names")
    begin
        Trace.Add('CFG=' + Format(Page.CFG.Value()));
    end;

    [TryFunction]
    local procedure Try4(var Page: TestRequestPage "LT RQM Names")
    begin
        Trace.Add('CCFG=' + Format(Page.CCFG.Value()));
    end;

    [TryFunction]
    local procedure Try5(var Page: TestRequestPage "LT RQM Names")
    begin
        Trace.Add('CRG=' + Format(Page.CRG.Value()));
    end;

    [TryFunction]
    local procedure Try6(var Page: TestRequestPage "LT RQM Names")
    begin
        Trace.Add('CCRG=' + Format(Page.CCRG.Value()));
    end;

    [TryFunction]
    local procedure Try7(var Page: TestRequestPage "LT RQM Names")
    begin
        Trace.Add('CFR=' + Format(Page.CFR.Value()));
    end;

    [TryFunction]
    local procedure Try8(var Page: TestRequestPage "LT RQM Names")
    begin
        Trace.Add('CCFR=' + Format(Page.CCFR.Value()));
    end;

    [TryFunction]
    local procedure Try9(var Page: TestRequestPage "LT RQM Prop F")
    begin
        Trace.Add('CEn enabled=' + Format(Format(Page.CEn.Enabled(), 0, 9)));
    end;

    [TryFunction]
    local procedure Try10(var Page: TestRequestPage "LT RQM Prop F")
    begin
        Trace.Add('CVi visible=' + Format(Format(Page.CVi.Visible(), 0, 9)));
    end;

    [TryFunction]
    local procedure Try11(var Page: TestRequestPage "LT RQM Prop FR")
    begin
        Trace.Add('CEn enabled=' + Format(Format(Page.CEn.Enabled(), 0, 9)));
    end;

    [TryFunction]
    local procedure Try12(var Page: TestRequestPage "LT RQM Prop FR")
    begin
        Trace.Add('CVi visible=' + Format(Format(Page.CVi.Visible(), 0, 9)));
    end;

    [TryFunction]
    local procedure Try13(var Page: TestRequestPage "LT RQM Prop FG")
    begin
        Trace.Add('CEn enabled=' + Format(Format(Page.CEn.Enabled(), 0, 9)));
    end;

    [TryFunction]
    local procedure Try14(var Page: TestRequestPage "LT RQM Prop FG")
    begin
        Trace.Add('CVi visible=' + Format(Format(Page.CVi.Visible(), 0, 9)));
    end;

    [TryFunction]
    local procedure Try15(var Page: TestRequestPage "LT RQM Prop FRG")
    begin
        Trace.Add('CEn enabled=' + Format(Format(Page.CEn.Enabled(), 0, 9)));
    end;

    [TryFunction]
    local procedure Try16(var Page: TestRequestPage "LT RQM Prop FRG")
    begin
        Trace.Add('CVi visible=' + Format(Format(Page.CVi.Visible(), 0, 9)));
    end;

    [TryFunction]
    local procedure Try17(var Page: TestRequestPage "LT RQM Prop RG")
    begin
        Trace.Add('CEn enabled=' + Format(Format(Page.CEn.Enabled(), 0, 9)));
    end;

    [TryFunction]
    local procedure Try18(var Page: TestRequestPage "LT RQM Prop RG")
    begin
        Trace.Add('CVi visible=' + Format(Format(Page.CVi.Visible(), 0, 9)));
    end;

    [TryFunction]
    local procedure Try19(var Page: TestRequestPage "LT RQM Names")
    begin
        Page.CN3.SetValue('set');
        Trace.Add('set CN3 ok');
    end;

    [TryFunction]
    local procedure Try20(var Page: TestRequestPage "LT RQM Names")
    begin
        Page.CFG.SetValue('set');
        Trace.Add('set CFG ok');
    end;

    [TryFunction]
    local procedure Try21(var Page: TestRequestPage "LT RQM Names")
    begin
        Page.CRG.SetValue('set');
        Trace.Add('set CRG ok');
    end;

    [TryFunction]
    local procedure Try22(var Page: TestRequestPage "LT RQM Names")
    begin
        Page.CFR.SetValue('set');
        Trace.Add('set CFR ok');
    end;

    [TryFunction]
    local procedure Try23(var Page: TestRequestPage "LT RQM Ext Names")
    begin
        Trace.Add('X3=' + Format(Page.X3.Value()));
    end;

    [TryFunction]
    local procedure Try24(var Page: TestRequestPage "LT RQM Ext Names")
    begin
        Trace.Add('CX3=' + Format(Page.CX3.Value()));
    end;

    [TryFunction]
    local procedure Try25(var Page: TestRequestPage "LT RQM Ext Names")
    begin
        Trace.Add('XFG=' + Format(Page.XFG.Value()));
    end;

    [TryFunction]
    local procedure Try26(var Page: TestRequestPage "LT RQM Ext Names")
    begin
        Trace.Add('CXFG=' + Format(Page.CXFG.Value()));
    end;

    [TryFunction]
    local procedure Try27(var Page: TestRequestPage "LT RQM Ext Names")
    begin
        Trace.Add('XFR=' + Format(Page.XFR.Value()));
    end;

    [TryFunction]
    local procedure Try28(var Page: TestRequestPage "LT RQM Ext Names")
    begin
        Trace.Add('CXFR=' + Format(Page.CXFR.Value()));
    end;

    [TryFunction]
    local procedure Try29(var Page: TestRequestPage "LT RQM Ext Names")
    begin
        Trace.Add('XRG=' + Format(Page.XRG.Value()));
    end;

    [TryFunction]
    local procedure Try30(var Page: TestRequestPage "LT RQM Ext Names")
    begin
        Trace.Add('CXRG=' + Format(Page.CXRG.Value()));
    end;

    [TryFunction]
    local procedure Try31(var Page: TestRequestPage "LT RQM Ext Names")
    begin
        Page.X3.SetValue('set');
        Trace.Add('set X3 ok');
    end;

    [TryFunction]
    local procedure Try32(var Page: TestRequestPage "LT RQM Ext Names")
    begin
        Page.XFG.SetValue('set');
        Trace.Add('set XFG ok');
    end;

    [TryFunction]
    local procedure Try33(var Page: TestRequestPage "LT RQM Ext Names")
    begin
        Page.XFR.SetValue('set');
        Trace.Add('set XFR ok');
    end;

    [TryFunction]
    local procedure Try34(var Page: TestRequestPage "LT RQM Ext Names")
    begin
        Page.XRG.SetValue('set');
        Trace.Add('set XRG ok');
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
