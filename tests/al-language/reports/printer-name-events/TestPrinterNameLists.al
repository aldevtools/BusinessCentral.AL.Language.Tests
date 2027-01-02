// Report runs whose rows are all dropped, and changes to the set of bound subscribers during the printer name event
// (al-runner 12693). Measured on BC 28.5.
//
// Every test compares one string, "<log>|ok" or "<log>|ERR <error text>". The log holds one entry per subscriber call
// and per report trigger, in order. fPN and fTR are the two ReportManagement events. Tpri is OnPreDataItem, Tpdi is
// OnPostDataItem.
//
// Skip/Break/PreBreak/View  the table has 2 rows and none reaches the output.
// Unbind_P/F                the subscriber with the lower object id unbinds the higher one during the event.
// Second_binder/Second_self a second instance of a codeunit is bound during the event, by a subscriber of a lower
//                           codeunit or by the first instance.

codeunit 52183 "PNE L Log"
{
    SingleInstance = true;

    var
        Txt: Text;
        ReportNo: Integer;

    procedure Add(S: Text)
    begin
        Txt += S + ';';
    end;

    procedure Take(): Text
    begin
        exit(Txt.TrimEnd(';'));
    end;

    procedure Setup(NewReportNo: Integer)
    begin
        ReportNo := NewReportNo;
        Txt := '';
    end;

    procedure Report(): Integer
    begin
        exit(ReportNo);
    end;
}

codeunit 52184 "PNE L Holder"
{
    SingleInstance = true;

    var
        FPN: Codeunit "PNE L fPN";
        FTR: Codeunit "PNE L fTR";
        UA: Codeunit "PNE L UA";
        UB: Codeunit "PNE L UB";
        FUA: Codeunit "PNE L FUA";
        FUB: Codeunit "PNE L FUB";
        BinderP: Codeunit "PNE L Binder P";
        P1: Codeunit "PNE L Twice P";
        P2: Codeunit "PNE L Twice P";
        F1: Codeunit "PNE L Twice F";
        F2: Codeunit "PNE L Twice F";

    procedure BindList(Keys: Text)
    var
        K: Text;
    begin
        foreach K in Keys.Split('+') do
            case K of
                'fPN':
                    BindSubscription(FPN);
                'fTR':
                    BindSubscription(FTR);
                'UA':
                    BindSubscription(UA);
                'UB':
                    BindSubscription(UB);
                'FUA':
                    BindSubscription(FUA);
                'FUB':
                    BindSubscription(FUB);
                'bP':
                    BindSubscription(BinderP);
                'P1':
                    begin
                        P1.SetTag('1');
                        BindSubscription(P1);
                    end;
                'F1':
                    begin
                        F1.SetTag('1');
                        BindSubscription(F1);
                    end;
            end;
    end;

    procedure BindSecondP()
    begin
        P2.SetTag('2');
        if BindSubscription(P2) then;
    end;

    procedure BindSecondF()
    begin
        F2.SetTag('2');
        if BindSubscription(F2) then;
    end;

    procedure DropUB()
    begin
        if UnbindSubscription(UB) then;
    end;

    procedure DropFUB()
    begin
        if UnbindSubscription(FUB) then;
    end;

    procedure UnbindAll()
    begin
        if UnbindSubscription(FPN) then;
        if UnbindSubscription(FTR) then;
        if UnbindSubscription(UA) then;
        if UnbindSubscription(UB) then;
        if UnbindSubscription(FUA) then;
        if UnbindSubscription(FUB) then;
        if UnbindSubscription(BinderP) then;
        if UnbindSubscription(P1) then;
        if UnbindSubscription(P2) then;
        if UnbindSubscription(F1) then;
        if UnbindSubscription(F2) then;
    end;
}

codeunit 52185 "PNE L fPN"
{
    EventSubscriberInstance = Manual;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::ReportManagement, 'OnAfterGetPrinterName', '', false, false)]
    local procedure S(ReportID: Integer; var PrinterName: Text[250])
    var
        L: Codeunit "PNE L Log";
    begin
        L.Add('fPN');
    end;
}

codeunit 52186 "PNE L fTR"
{
    EventSubscriberInstance = Manual;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::ReportManagement, 'OnAfterGetPaperTrayForReport', '', false, false)]
    local procedure S(ReportID: Integer; var FirstPage: Integer; var DefaultPage: Integer; var LastPage: Integer)
    var
        L: Codeunit "PNE L Log";
    begin
        L.Add('fTR');
    end;
}

codeunit 52187 "PNE L UA"
{
    EventSubscriberInstance = Manual;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Reporting Triggers", 'GetPrinterName', '', false, false)]
    local procedure S(ReportID: Integer; var PrinterName: Text[250])
    var
        L: Codeunit "PNE L Log";
        H: Codeunit "PNE L Holder";
    begin
        L.Add('UA');
        H.DropUB();
    end;
}

codeunit 52188 "PNE L UB"
{
    EventSubscriberInstance = Manual;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Reporting Triggers", 'GetPrinterName', '', false, false)]
    local procedure S(ReportID: Integer; var PrinterName: Text[250])
    var
        L: Codeunit "PNE L Log";
    begin
        L.Add('UB');
    end;
}

codeunit 52189 "PNE L FUA"
{
    EventSubscriberInstance = Manual;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::ReportManagement, 'OnAfterGetPrinterName', '', false, false)]
    local procedure S(ReportID: Integer; var PrinterName: Text[250])
    var
        L: Codeunit "PNE L Log";
        H: Codeunit "PNE L Holder";
    begin
        L.Add('FUA');
        H.DropFUB();
    end;
}

codeunit 52190 "PNE L FUB"
{
    EventSubscriberInstance = Manual;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::ReportManagement, 'OnAfterGetPrinterName', '', false, false)]
    local procedure S(ReportID: Integer; var PrinterName: Text[250])
    var
        L: Codeunit "PNE L Log";
    begin
        L.Add('FUB');
    end;
}

// The object id is lower than that of the codeunit whose second instance it binds.
codeunit 52191 "PNE L Binder P"
{
    EventSubscriberInstance = Manual;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Reporting Triggers", 'GetPrinterName', '', false, false)]
    local procedure S(ReportID: Integer; var PrinterName: Text[250])
    var
        L: Codeunit "PNE L Log";
        H: Codeunit "PNE L Holder";
    begin
        L.Add('bP');
        H.BindSecondP();
    end;
}

codeunit 52192 "PNE L Twice P"
{
    EventSubscriberInstance = Manual;

    var
        Tag: Text;

    procedure SetTag(NewTag: Text)
    begin
        Tag := NewTag;
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Reporting Triggers", 'GetPrinterName', '', false, false)]
    local procedure S(ReportID: Integer; var PrinterName: Text[250])
    var
        L: Codeunit "PNE L Log";
        H: Codeunit "PNE L Holder";
    begin
        L.Add('P' + Tag);
        if Tag = '1' then
            H.BindSecondP();
    end;
}

codeunit 52193 "PNE L Twice F"
{
    EventSubscriberInstance = Manual;

    var
        Tag: Text;

    procedure SetTag(NewTag: Text)
    begin
        Tag := NewTag;
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::ReportManagement, 'OnAfterGetPrinterName', '', false, false)]
    local procedure S(ReportID: Integer; var PrinterName: Text[250])
    var
        L: Codeunit "PNE L Log";
        H: Codeunit "PNE L Holder";
    begin
        L.Add('F' + Tag);
        if Tag = '1' then
            H.BindSecondF();
    end;
}

codeunit 52194 "PNE L Runner"
{
    trigger OnRun()
    var
        L: Codeunit "PNE L Log";
    begin
        Report.Run(L.Report(), false);
    end;
}

report 60119 "PNE L Skip"
{
    DefaultRenderingLayout = Lay;
    dataset
    {
        dataitem(T; "PNE Row")
        {
            column(N; No) { }
            trigger OnAfterGetRecord()
            begin
                L.Add('Tagr');
                CurrReport.Skip();
            end;

            trigger OnPostDataItem()
            begin
                L.Add('Tpdi');
            end;
        }
    }
    rendering { layout(Lay) { Type = RDLC; LayoutFile = 'PneListSkip.rdlc'; } }

    trigger OnPreReport()
    begin
        L.Add('Tpre');
    end;

    trigger OnPostReport()
    begin
        L.Add('Tpost');
    end;

    var
        L: Codeunit "PNE L Log";
}

report 60120 "PNE L Break"
{
    DefaultRenderingLayout = Lay;
    dataset
    {
        dataitem(T; "PNE Row")
        {
            column(N; No) { }
            trigger OnAfterGetRecord()
            begin
                L.Add('Tagr');
                CurrReport.Break();
            end;

            trigger OnPostDataItem()
            begin
                L.Add('Tpdi');
            end;
        }
    }
    rendering { layout(Lay) { Type = RDLC; LayoutFile = 'PneListBreak.rdlc'; } }

    trigger OnPreReport()
    begin
        L.Add('Tpre');
    end;

    trigger OnPostReport()
    begin
        L.Add('Tpost');
    end;

    var
        L: Codeunit "PNE L Log";
}

report 60121 "PNE L PreBreak"
{
    DefaultRenderingLayout = Lay;
    dataset
    {
        dataitem(T; "PNE Row")
        {
            column(N; No) { }
            trigger OnPreDataItem()
            begin
                L.Add('Tpri');
                CurrReport.Break();
            end;

            trigger OnAfterGetRecord()
            begin
                L.Add('Tagr');
            end;

            trigger OnPostDataItem()
            begin
                L.Add('Tpdi');
            end;
        }
    }
    rendering { layout(Lay) { Type = RDLC; LayoutFile = 'PneListPreBreak.rdlc'; } }

    trigger OnPreReport()
    begin
        L.Add('Tpre');
    end;

    trigger OnPostReport()
    begin
        L.Add('Tpost');
    end;

    var
        L: Codeunit "PNE L Log";
}

report 60122 "PNE L View"
{
    DefaultRenderingLayout = Lay;
    dataset
    {
        dataitem(T; "PNE Row")
        {
            DataItemTableView = sorting(No) where(No = const(-1));
            column(N; No) { }
            trigger OnAfterGetRecord()
            begin
                L.Add('Tagr');
            end;

            trigger OnPostDataItem()
            begin
                L.Add('Tpdi');
            end;
        }
    }
    rendering { layout(Lay) { Type = RDLC; LayoutFile = 'PneListView.rdlc'; } }

    trigger OnPreReport()
    begin
        L.Add('Tpre');
    end;

    trigger OnPostReport()
    begin
        L.Add('Tpost');
    end;

    var
        L: Codeunit "PNE L Log";
}

report 60123 "PNE L Plain"
{
    DefaultRenderingLayout = Lay;
    dataset
    {
        dataitem(T; "PNE Row")
        {
            column(N; No) { }
            trigger OnAfterGetRecord()
            begin
                L.Add('Tagr');
            end;

            trigger OnPostDataItem()
            begin
                L.Add('Tpdi');
            end;
        }
    }
    rendering { layout(Lay) { Type = RDLC; LayoutFile = 'PneListPlain.rdlc'; } }

    trigger OnPreReport()
    begin
        L.Add('Tpre');
    end;

    trigger OnPostReport()
    begin
        L.Add('Tpost');
    end;

    var
        L: Codeunit "PNE L Log";
}

codeunit 52195 "Test Printer Name Lists"
{
    Subtype = Test;

    var
        Assert: Codeunit Assert;

    [Test] procedure Skip_run_fwd_r2() begin Chk(Report::"PNE L Skip", 'fPN+fTR', 'fPN;fTR;Tpre;Tagr;Tagr;Tpdi|#E'); end;
    [Test] procedure Break_run_fwd_r2() begin Chk(Report::"PNE L Break", 'fPN+fTR', 'fPN;fTR;Tpre;Tagr;Tpdi|#E'); end;
    [Test] procedure PreBreak_run_fwd_r2() begin Chk(Report::"PNE L PreBreak", 'fPN+fTR', 'fPN;fTR;Tpre;Tpri;Tpdi|#E'); end;
    [Test] procedure View_run_fwd_r2() begin Chk(Report::"PNE L View", 'fPN+fTR', 'fPN;fTR;Tpre;Tpdi|#E'); end;
    [Test] procedure Unbind_P_r2() begin Chk(Report::"PNE L Plain", 'UA+UB', 'UA;Tpre;Tagr;Tagr;Tpdi;Tpost|ok'); end;
    [Test] procedure Unbind_F_r2() begin Chk(Report::"PNE L Plain", 'FUA+FUB', 'FUA;Tpre;Tagr;Tagr;Tpdi;Tpost|ok'); end;
    [Test] procedure Second_binder_P_r2() begin Chk(Report::"PNE L Plain", 'bP+P1', 'bP;P1;P2;Tpre;Tagr;Tagr;Tpdi;Tpost|ok'); end;
    [Test] procedure Second_self_P_r2() begin Chk(Report::"PNE L Plain", 'P1', 'P1;Tpre;Tagr;Tagr;Tpdi;Tpost|ok'); end;
    [Test] procedure Second_self_F_r2() begin Chk(Report::"PNE L Plain", 'F1', 'F1;Tpre;Tagr;Tagr;Tpdi;Tpost|ok'); end;

    local procedure Chk(ReportNo: Integer; BindList: Text; Expected: Text)
    var
        Row: Record "PNE Row";
        L: Codeunit "PNE L Log";
        B: Codeunit "PNE L Holder";
        Res: Text;
        I: Integer;
    begin
        B.UnbindAll();
        Row.DeleteAll();
        for I := 1 to 2 do begin
            Row.No := I;
            Row.Insert();
        end;
        L.Setup(ReportNo);
        Commit();
        B.BindList(BindList);
        if Codeunit.Run(Codeunit::"PNE L Runner") then
            Res := 'ok'
        else
            Res := 'ERR ' + CopyStr(GetLastErrorText(), 1, 200);
        B.UnbindAll();
        Res := L.Take() + '|' + Res;
        Row.DeleteAll();
        Commit();
        Assert.AreEqual(Expected.Replace('#E', 'ERR The report couldn’t be generated, because it was empty. Adjust your filters and try again.'),
            Res, 'calls and result');
    end;
}
