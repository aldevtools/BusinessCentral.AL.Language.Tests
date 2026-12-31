// Fixtures of ClearAllRunningReportRouteTests.al.
// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/system/system-clearall-method

table 67025 "CARMRow"
{
    fields
    {
        field(1; "No."; Integer) { }
        field(2; Data; Blob) { }
    }
    keys { key(PK; "No.") { Clustered = true; } }
}

interface "CARMClearer"
{
    procedure DoClear();
}

codeunit 67027 "CARMCtl"
{
    SingleInstance = true;

    var
        Clearer: Interface "CARMClearer";
        ActAt: Text;
        Ending: Text;
        Log: Text;
        Acted: Boolean;

    procedure Start(NewClearer: Interface "CARMClearer"; NewEnding: Text)
    begin
        Clearer := NewClearer;
        Ending := NewEnding;
        ActAt := '';
        Log := '';
        Acted := false;
    end;

    procedure Arm(Site: Text)
    begin
        ActAt := Site;
    end;

    procedure Add(Msg: Text)
    begin
        Log += Msg + ';';
    end;

    procedure Read(): Text
    begin
        exit(Log);
    end;

    procedure EndKind(): Text
    begin
        exit(Ending);
    end;

    procedure Hit(Name: Text; Num: Integer): Boolean
    begin
        Add(Name + '=' + Format(Num));
        if (ActAt <> Name) or Acted then
            exit(false);
        Acted := true;
        Clearer.DoClear();
        exit(true);
    end;
}

codeunit 67028 "CARMBase"
{
    procedure Setup(Rows: Integer)
    var
        Row: Record "CARMRow";
        I: Integer;
    begin
        Row.DeleteAll();
        for I := 1 to Rows do begin
            Row."No." := I;
            Row.Insert();
        end;
        Commit();
    end;
}

report 67027 "CARM P1"
{
    ProcessingOnly = true;

    dataset
    {
        dataitem(A; "CARMRow")
        {
            trigger OnPreDataItem()
            begin
                if Hook('OnPreDataItem') then
                    exit;
            end;

            trigger OnAfterGetRecord()
            begin
                if Hook('OnAfterGetRecord') then
                    exit;
            end;

            trigger OnPostDataItem()
            begin
                if Hook('OnPostDataItem') then
                    exit;
            end;
        }
    }

    requestpage
    {
        layout
        {
            area(Content) { }
        }
        trigger OnOpenPage()
        begin
            if Hook('ReqOpen') then
                exit;
        end;

        trigger OnQueryClosePage(CloseAction: Action): Boolean
        begin
            if Hook('ReqClose') then
                exit(true);
            exit(true);
        end;
    }

    trigger OnInitReport()
    begin
        if Hook('OnInitReport') then
            exit;
    end;

    trigger OnPreReport()
    begin
        if Hook('OnPreReport') then
            exit;
    end;

    trigger OnPostReport()
    begin
        if Hook('OnPostReport') then
            exit;
    end;

    var
        TempOwn: Record "CARMRow" temporary;
        Num: Integer;

    local procedure Hook(Name: Text): Boolean
    var
        Ctl: Codeunit "CARMCtl";
    begin
        if not Ctl.Hit(Name, Num) then
            exit(false);
        Ctl.Add(Name + ':after=' + Format(Num));
        case Ctl.EndKind() of
            'exit', 'exitvalue':
                exit(true);
            'skip':
                CurrReport.Skip();
            'quit':
                CurrReport.Quit();
        end;
        exit(false);
    end;

    procedure InHandler(): Boolean
    begin
        exit(Hook('handler'));
    end;

    procedure CallBack(): Integer
    var
        Ctl: Codeunit "CARMCtl";
    begin
        Num := 7;
        if Hook('proc') then begin
            if Ctl.EndKind() = 'exitvalue' then
                exit(Num);
            exit;
        end;
    end;

    procedure SetNum(NewNum: Integer)
    begin
        Num := NewNum;
    end;

    procedure AddRow(NewNo: Integer)
    begin
        TempOwn."No." := NewNo;
        TempOwn.Insert();
    end;

    procedure State(): Text
    begin
        exit(StrSubstNo('%1/%2', Num, TempOwn.Count()));
    end;
}

report 67028 "CARM L1"
{
    DefaultLayout = RDLC;
    RDLCLayout = './codeunits/clear-instance/ClearAllRunningReportL1.rdl';

    dataset
    {
        dataitem(A; "CARMRow")
        {
            column(No_; "No.") { }

            trigger OnPreDataItem()
            begin
                if Hook('OnPreDataItem') then
                    exit;
            end;

            trigger OnAfterGetRecord()
            begin
                if Hook('OnAfterGetRecord') then
                    exit;
            end;
        }
    }

    trigger OnPostReport()
    begin
        if Hook('OnPostReport') then
            exit;
    end;

    var
        TempOwn: Record "CARMRow" temporary;
        Num: Integer;

    local procedure Hook(Name: Text): Boolean
    var
        Ctl: Codeunit "CARMCtl";
    begin
        if not Ctl.Hit(Name, Num) then
            exit(false);
        Ctl.Add(Name + ':after=' + Format(Num));
        exit(false);
    end;

    procedure InHandler(): Boolean
    begin
        exit(Hook('handler'));
    end;

    procedure CallBack(): Integer
    begin
        Num := 7;
        if Hook('proc') then
            exit;
    end;

    procedure SetNum(NewNum: Integer)
    begin
        Num := NewNum;
    end;

    procedure AddRow(NewNo: Integer)
    begin
        TempOwn."No." := NewNo;
        TempOwn.Insert();
    end;

    procedure State(): Text
    begin
        exit(StrSubstNo('%1/%2', Num, TempOwn.Count()));
    end;
}

report 67029 "CARM P0"
{
    ProcessingOnly = true;

    trigger OnInitReport()
    begin
        Hook('OnInitReport');
    end;

    trigger OnPreReport()
    begin
        Hook('OnPreReport');
    end;

    trigger OnPostReport()
    begin
        Hook('OnPostReport');
    end;

    var
        TempOwn: Record "CARMRow" temporary;
        Num: Integer;

    local procedure Hook(Name: Text)
    var
        Ctl: Codeunit "CARMCtl";
    begin
        if Ctl.Hit(Name, Num) then
            Ctl.Add(Name + ':after=' + Format(Num));
    end;

    procedure CallBack()
    begin
        Num := 7;
        Hook('proc');
    end;

    procedure SetNum(NewNum: Integer)
    begin
        Num := NewNum;
    end;

    procedure AddRow(NewNo: Integer)
    begin
        TempOwn."No." := NewNo;
        TempOwn.Insert();
    end;

    procedure State(): Text
    begin
        exit(StrSubstNo('%1/%2', Num, TempOwn.Count()));
    end;
}

report 67030 "CARM P2N"
{
    ProcessingOnly = true;

    dataset
    {
        dataitem(A; "CARMRow")
        {
            dataitem(B; "CARMRow")
            {
                trigger OnPreDataItem()
                begin
                    Hook('B.OnPreDataItem');
                end;

                trigger OnAfterGetRecord()
                begin
                    Hook('B.OnAfterGetRecord');
                end;
            }

            trigger OnPreDataItem()
            begin
                Hook('OnPreDataItem');
            end;

            trigger OnAfterGetRecord()
            begin
                Hook('OnAfterGetRecord');
            end;
        }
    }

    var
        TempOwn: Record "CARMRow" temporary;
        Num: Integer;

    local procedure Hook(Name: Text)
    var
        Ctl: Codeunit "CARMCtl";
    begin
        if Ctl.Hit(Name, Num) then
            Ctl.Add(Name + ':after=' + Format(Num));
    end;

    procedure CallBack()
    begin
        Num := 7;
        Hook('proc');
    end;

    procedure SetNum(NewNum: Integer)
    begin
        Num := NewNum;
    end;

    procedure AddRow(NewNo: Integer)
    begin
        TempOwn."No." := NewNo;
        TempOwn.Insert();
    end;

    procedure State(): Text
    begin
        exit(StrSubstNo('%1/%2', Num, TempOwn.Count()));
    end;
}

report 67031 "CARM P2S"
{
    ProcessingOnly = true;

    dataset
    {
        dataitem(A; "CARMRow")
        {
            trigger OnPreDataItem()
            begin
                Hook('OnPreDataItem');
            end;

            trigger OnAfterGetRecord()
            begin
                Hook('OnAfterGetRecord');
            end;
        }
        dataitem(B; "CARMRow")
        {
            trigger OnPreDataItem()
            begin
                Hook('B.OnPreDataItem');
            end;

            trigger OnAfterGetRecord()
            begin
                Hook('B.OnAfterGetRecord');
            end;
        }
    }

    var
        TempOwn: Record "CARMRow" temporary;
        Num: Integer;

    local procedure Hook(Name: Text)
    var
        Ctl: Codeunit "CARMCtl";
    begin
        if Ctl.Hit(Name, Num) then
            Ctl.Add(Name + ':after=' + Format(Num));
    end;

    procedure CallBack()
    begin
        Num := 7;
        Hook('proc');
    end;

    procedure SetNum(NewNum: Integer)
    begin
        Num := NewNum;
    end;

    procedure AddRow(NewNo: Integer)
    begin
        TempOwn."No." := NewNo;
        TempOwn.Insert();
    end;

    procedure State(): Text
    begin
        exit(StrSubstNo('%1/%2', Num, TempOwn.Count()));
    end;
}

report 67032 "CARM P1X"
{
    ProcessingOnly = true;

    dataset
    {
        dataitem(A; "CARMRow")
        {
            trigger OnPreDataItem()
            begin
                Hook('OnPreDataItem');
            end;

            trigger OnAfterGetRecord()
            begin
                Hook('OnAfterGetRecord');
            end;
        }
    }

    var
        TempOwn: Record "CARMRow" temporary;
        Num: Integer;

    local procedure Hook(Name: Text)
    var
        Ctl: Codeunit "CARMCtl";
    begin
        if Ctl.Hit(Name, Num) then
            Ctl.Add(Name + ':after=' + Format(Num));
    end;

    procedure CallBack()
    begin
        Num := 7;
        Hook('proc');
    end;

    procedure SetNum(NewNum: Integer)
    begin
        Num := NewNum;
    end;

    procedure AddRow(NewNo: Integer)
    begin
        TempOwn."No." := NewNo;
        TempOwn.Insert();
    end;

    procedure State(): Text
    begin
        exit(StrSubstNo('%1/%2', Num, TempOwn.Count()));
    end;
}

reportextension 67025 "CARM P1X Ext" extends "CARM P1X"
{
    dataset
    {
        modify(A)
        {
            trigger OnAfterAfterGetRecord()
            begin
                ExtNum += 1;
            end;
        }
    }

    var
        ExtNum: Integer;
}

report 67033 "CARM N1"
{
    ProcessingOnly = true;

    dataset
    {
        dataitem(A; "CARMRow")
        {
            trigger OnPreDataItem()
            begin
                Hook('OnPreDataItem');
            end;

            trigger OnAfterGetRecord()
            begin
                Hook('OnAfterGetRecord');
            end;
        }
    }

    var
        Num: Integer;

    local procedure Hook(Name: Text)
    var
        Ctl: Codeunit "CARMCtl";
    begin
        if Ctl.Hit(Name, Num) then
            Ctl.Add(Name + ':after=' + Format(Num));
    end;

    procedure CallBack()
    begin
        Num := 7;
        Hook('proc');
    end;

    procedure SetNum(NewNum: Integer)
    begin
        Num := NewNum;
    end;

    procedure State(): Text
    begin
        exit(StrSubstNo('%1/-', Num));
    end;
}

codeunit 67029 "CARMStore"
{
    var
        TempRow: Record "CARMRow" temporary;
        P1: Report "CARM P1";
        L1: Report "CARM L1";
        P0: Report "CARM P0";
        P2N: Report "CARM P2N";
        P2S: Report "CARM P2S";
        P1X: Report "CARM P1X";
        N1: Report "CARM N1";
        Num: Integer;

    procedure Use(Rep: Text; WithRows: Boolean)
    begin
        Num := 3;
        TempRow."No." := 1;
        TempRow.Insert();
        case Rep of
            'P1':
                begin
                    P1.SetNum(5);
                    if WithRows then
                        P1.AddRow(1);
                end;
            'L1':
                begin
                    L1.SetNum(5);
                    if WithRows then
                        L1.AddRow(1);
                end;
            'P0':
                begin
                    P0.SetNum(5);
                    if WithRows then
                        P0.AddRow(1);
                end;
            'P2N':
                begin
                    P2N.SetNum(5);
                    if WithRows then
                        P2N.AddRow(1);
                end;
            'P2S':
                begin
                    P2S.SetNum(5);
                    if WithRows then
                        P2S.AddRow(1);
                end;
            'P1X':
                begin
                    P1X.SetNum(5);
                    if WithRows then
                        P1X.AddRow(1);
                end;
            'N1':
                N1.SetNum(5);
        end;
    end;

    procedure NoRequestPage(Rep: Text)
    begin
        case Rep of
            'P1':
                P1.UseRequestPage(false);
            'L1':
                L1.UseRequestPage(false);
            'P0':
                P0.UseRequestPage(false);
            'P2N':
                P2N.UseRequestPage(false);
            'P2S':
                P2S.UseRequestPage(false);
            'P1X':
                P1X.UseRequestPage(false);
            'N1':
                N1.UseRequestPage(false);
        end;
    end;

    procedure Go(Rep: Text; Route: Text)
    var
        Row: Record "CARMRow";
        Out: OutStream;
    begin
        Row.Data.CreateOutStream(Out);
        case Rep + ' ' + Route of
            'P1 run', 'P1 reqrun':
                P1.Run();
            'P1 runmodal':
                P1.RunModal();
            'P1 execute':
                P1.Execute('');
            'L1 run':
                L1.Run();
            'L1 runmodal':
                L1.RunModal();
            'L1 execute':
                L1.Execute('');
            'L1 print':
                L1.Print('');
            'L1 xml':
                L1.SaveAs('', ReportFormat::Xml, Out);
            'L1 pdf':
                L1.SaveAs('', ReportFormat::Pdf, Out);
            'L1 excel':
                L1.SaveAs('', ReportFormat::Excel, Out);
            'L1 word':
                L1.SaveAs('', ReportFormat::Word, Out);
            'L1 srun':
                Report.Run(Report::"CARM L1", false);
            'L1 srunmodal':
                Report.RunModal(Report::"CARM L1", false);
            'P0 run':
                P0.Run();
            'P2N run':
                P2N.Run();
            'P2S run':
                P2S.Run();
            'P1X run':
                P1X.Run();
            'N1 run':
                N1.Run();
        end;
    end;

    procedure Proc(Rep: Text)
    var
        Ctl: Codeunit "CARMCtl";
    begin
        case Rep of
            'P1':
                Ctl.Add('value=' + Format(P1.CallBack()));
            'L1':
                Ctl.Add('value=' + Format(L1.CallBack()));
            'P0':
                P0.CallBack();
            'P2N':
                P2N.CallBack();
            'P2S':
                P2S.CallBack();
            'P1X':
                P1X.CallBack();
            'N1':
                N1.CallBack();
        end;
    end;

    procedure State(Rep: Text): Text
    var
        R: Text;
    begin
        case Rep of
            'P1':
                R := P1.State();
            'L1':
                R := L1.State();
            'P0':
                R := P0.State();
            'P2N':
                R := P2N.State();
            'P2S':
                R := P2S.State();
            'P1X':
                R := P1X.State();
            'N1':
                R := N1.State();
        end;
        exit(StrSubstNo('num=%1 rows=%2 r=%3', Num, TempRow.Count(), R));
    end;
}
