// Static subscribers to the two ReportManagement events, with and without a data row (al-runner 12693). Measured on
// BC 28.5. They have their own report and log, and they answer only for that report.

codeunit 52179 "PNE S Log"
{
    SingleInstance = true;

    var
        Txt: Text;
        WriteName: Boolean;

    procedure Add(S: Text)
    begin
        Txt += S + ';';
    end;

    procedure Take(): Text
    begin
        exit(Txt.TrimEnd(';'));
    end;

    procedure Setup(Name: Boolean)
    begin
        WriteName := Name;
        Txt := '';
    end;

    procedure Writes(): Boolean
    begin
        exit(WriteName);
    end;
}

report 60118 "PNE S Rdlc"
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
        }
    }
    rendering { layout(Lay) { Type = RDLC; LayoutFile = 'PneStatic.rdlc'; } }

    trigger OnPreReport()
    begin
        L.Add('Tpre');
    end;

    trigger OnPostReport()
    begin
        L.Add('Tpost');
    end;

    var
        L: Codeunit "PNE S Log";
}

codeunit 52180 "PNE S Subscribers"
{
    [EventSubscriber(ObjectType::Codeunit, Codeunit::ReportManagement, 'OnAfterGetPrinterName', '', false, false)]
    local procedure F1(ReportID: Integer; var PrinterName: Text[250])
    var
        L: Codeunit "PNE S Log";
    begin
        if ReportID <> Report::"PNE S Rdlc" then
            exit;
        L.Add('s.fPN(' + Format(ReportID) + ',' + PrinterName + ')');
        if L.Writes() then
            PrinterName := 'PROBE PRINTER';
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::ReportManagement, 'OnAfterGetPaperTrayForReport', '', false, false)]
    local procedure F2(ReportID: Integer)
    var
        L: Codeunit "PNE S Log";
    begin
        if ReportID = Report::"PNE S Rdlc" then
            L.Add('s.fTR(' + Format(ReportID) + ')');
    end;
}

codeunit 52181 "PNE S Runner"
{
    trigger OnRun()
    begin
        Report.Run(Report::"PNE S Rdlc", false);
    end;
}

codeunit 52182 "Test Printer Name Static"
{
    Subtype = Test;

    var
        Assert: Codeunit Assert;
        Subscribers: Codeunit "PNE S Subscribers";

    [Test] procedure CS_none_r0_n0() begin Chk(0, false, 's.fPN(60118,);s.fTR(60118);Tpre|#E'); end;
    [Test] procedure CS_none_r2_n0() begin Chk(2, false, 's.fPN(60118,);s.fTR(60118);Tpre;Tagr;Tagr;Tpost|ok'); end;
    [Test] procedure CS_none_r0_n1() begin Chk(0, true, 's.fPN(60118,);s.fTR(60118);Tpre|#E'); end;
    [Test] procedure CS_none_r2_n1() begin Chk(2, true, 's.fPN(60118,);s.fTR(60118);Tpre;Tagr;Tagr;Tpost|ok'); end;

    local procedure Chk(Rows: Integer; WriteName: Boolean; Expected: Text)
    var
        Row: Record "PNE Row";
        L: Codeunit "PNE S Log";
        Res: Text;
        I: Integer;
    begin
        Row.DeleteAll();
        for I := 1 to Rows do begin
            Row.No := I;
            Row.Insert();
        end;
        L.Setup(WriteName);
        Commit();
        if Codeunit.Run(Codeunit::"PNE S Runner") then
            Res := 'ok'
        else
            Res := 'ERR ' + CopyStr(GetLastErrorText(), 1, 200);
        Res := L.Take() + '|' + Res;
        Row.DeleteAll();
        Commit();
        Assert.AreEqual(Expected.Replace('#E', 'ERR The report couldn’t be generated, because it was empty. Adjust your filters and try again.'),
            Res, 'calls and result');
    end;
}
