// Fixtures of ClearAllRunningReportCloseTests.al. The table "CARMRow", the interface "CARMClearer" and the codeunit
// "CARMBase" come from ClearAllRunningReportRouteObjects.al.
// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/system/system-clearall-method

codeunit 69780 "CARMCCtl"
{
    SingleInstance = true;

    var
        Clearer: Interface "CARMClearer";
        ActAt: Text;
        Log: Text;
        Ret: Boolean;
        Cancel: Boolean;
        Acted: Boolean;

    procedure Start(NewClearer: Interface "CARMClearer")
    begin
        Clearer := NewClearer;
        ActAt := '';
        Log := '';
        Ret := true;
        Cancel := false;
        Acted := false;
    end;

    procedure SetClose(NewCancel: Boolean; NewRet: Boolean)
    begin
        Cancel := NewCancel;
        Ret := NewRet;
    end;

    procedure UseCancel(): Boolean
    begin
        exit(Cancel);
    end;

    procedure Returns(): Boolean
    begin
        exit(Ret);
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

    procedure Hit(Name: Text; Num: Integer): Boolean
    begin
        Add(Name + '=' + Format(Num));
        if (ActAt <> Name) or Acted then
            exit(false);
        Acted := true;
        Clearer.DoClear();
        Add(Name + ':cleared');
        exit(true);
    end;
}

report 67180 "CARMC RQ"
{
    ProcessingOnly = true;

    dataset
    {
        dataitem(A; "CARMRow")
        {
            trigger OnPreDataItem()
            var
                Ctl: Codeunit "CARMCCtl";
            begin
                Ctl.Hit('OnPreDataItem', Num);
            end;
        }
    }

    requestpage
    {
        layout
        {
            area(Content) { }
        }
        trigger OnQueryClosePage(CloseAction: Action): Boolean
        var
            Ctl: Codeunit "CARMCCtl";
        begin
            if Ctl.Hit('ReqClose', Num) then
                Ctl.Add('ReqClose:after=' + Format(Num));
            exit(Ctl.Returns());
        end;
    }

    trigger OnPostReport()
    var
        Ctl: Codeunit "CARMCCtl";
    begin
        Ctl.Hit('OnPostReport', Num);
    end;

    var
        TempOwn: Record "CARMRow" temporary;
        Num: Integer;

    procedure Init()
    begin
        Num := 5;
        TempOwn."No." := 1;
        TempOwn.Insert();
    end;

    procedure State(): Text
    begin
        exit(StrSubstNo('%1/%2', Num, TempOwn.Count()));
    end;
}

// Nested data items, the parent item has a column.
report 67181 "CARMC NPC"
{
    ProcessingOnly = true;
    UseRequestPage = false;

    dataset
    {
        dataitem(A; "CARMRow")
        {
            column(No_; "No.") { }
            dataitem(B; "CARMRow")
            {
                trigger OnPreDataItem()
                var
                    Ctl: Codeunit "CARMCCtl";
                begin
                    Ctl.Hit('B.Pre', Num);
                end;

                trigger OnAfterGetRecord()
                var
                    Ctl: Codeunit "CARMCCtl";
                begin
                    if Ctl.Hit('B.After', Num) then
                        Ctl.Add('after=' + Format(Num));
                end;
            }
        }
    }

    var
        TempOwn: Record "CARMRow" temporary;
        Num: Integer;

    procedure Init()
    begin
        Num := 5;
        TempOwn."No." := 1;
        TempOwn.Insert();
    end;

    procedure State(): Text
    begin
        exit(StrSubstNo('%1/%2', Num, TempOwn.Count()));
    end;
}

// Sibling data items, the first one has a column.
report 67182 "CARMC SB"
{
    ProcessingOnly = true;
    UseRequestPage = false;

    dataset
    {
        dataitem(A; "CARMRow")
        {
            column(No_; "No.") { }
        }
        dataitem(B; "CARMRow")
        {
            trigger OnPreDataItem()
            var
                Ctl: Codeunit "CARMCCtl";
            begin
                Ctl.Hit('B.Pre', Num);
            end;

            trigger OnAfterGetRecord()
            var
                Ctl: Codeunit "CARMCCtl";
            begin
                if Ctl.Hit('B.After', Num) then
                    Ctl.Add('after=' + Format(Num));
            end;
        }
    }

    var
        TempOwn: Record "CARMRow" temporary;
        Num: Integer;

    procedure Init()
    begin
        Num := 5;
        TempOwn."No." := 1;
        TempOwn.Insert();
    end;

    procedure State(): Text
    begin
        exit(StrSubstNo('%1/%2', Num, TempOwn.Count()));
    end;
}

// Sibling data items, the second one has a column.
report 67183 "CARMC SA"
{
    ProcessingOnly = true;
    UseRequestPage = false;

    dataset
    {
        dataitem(A; "CARMRow")
        {
            trigger OnPreDataItem()
            var
                Ctl: Codeunit "CARMCCtl";
            begin
                Ctl.Hit('A.Pre', Num);
            end;

            trigger OnAfterGetRecord()
            var
                Ctl: Codeunit "CARMCCtl";
            begin
                if Ctl.Hit('A.After', Num) then
                    Ctl.Add('after=' + Format(Num));
            end;
        }
        dataitem(B; "CARMRow")
        {
            column(No_; "No.") { }
        }
    }

    var
        TempOwn: Record "CARMRow" temporary;
        Num: Integer;

    procedure Init()
    begin
        Num := 5;
        TempOwn."No." := 1;
        TempOwn.Insert();
    end;

    procedure State(): Text
    begin
        exit(StrSubstNo('%1/%2', Num, TempOwn.Count()));
    end;
}

// One data item; the reportextension "CARMC XT Ext" adds its own triggers to it.
report 67184 "CARMC XT"
{
    ProcessingOnly = true;
    UseRequestPage = false;

    dataset
    {
        dataitem(A; "CARMRow")
        {
            trigger OnPreDataItem()
            var
                Ctl: Codeunit "CARMCCtl";
            begin
                if Ctl.Hit('A.Pre', Num) then
                    Ctl.Add('after=' + Format(Num));
            end;

            trigger OnAfterGetRecord()
            var
                Ctl: Codeunit "CARMCCtl";
            begin
                if Ctl.Hit('A.After', Num) then
                    Ctl.Add('after=' + Format(Num));
            end;

            trigger OnPostDataItem()
            var
                Ctl: Codeunit "CARMCCtl";
            begin
                Ctl.Hit('A.Post', Num);
            end;
        }
    }

    var
        TempOwn: Record "CARMRow" temporary;
        Num: Integer;

    procedure Init()
    begin
        Num := 5;
        TempOwn."No." := 1;
        TempOwn.Insert();
    end;

    procedure State(): Text
    begin
        exit(StrSubstNo('%1/%2', Num, TempOwn.Count()));
    end;
}

reportextension 67185 "CARMC XT Ext" extends "CARMC XT"
{
    dataset
    {
        modify(A)
        {
            trigger OnBeforePreDataItem()
            var
                Ctl: Codeunit "CARMCCtl";
            begin
                Ctl.Hit('X.BeforePre', 0);
            end;

            trigger OnAfterPreDataItem()
            var
                Ctl: Codeunit "CARMCCtl";
            begin
                Ctl.Hit('X.AfterPre', 0);
            end;

            trigger OnBeforeAfterGetRecord()
            var
                Ctl: Codeunit "CARMCCtl";
            begin
                Ctl.Hit('X.BeforeAfter', 0);
            end;

            trigger OnAfterAfterGetRecord()
            var
                Ctl: Codeunit "CARMCCtl";
            begin
                Ctl.Hit('X.AfterAfter', 0);
            end;
        }
    }
}

codeunit 69781 "CARMCClose Store"
{
    var
        TempRow: Record "CARMRow" temporary;
        R: Report "CARMC RQ";
        Num: Integer;

    procedure Use()
    begin
        Num := 3;
        TempRow."No." := 1;
        TempRow.Insert();
        R.Init();
    end;

    procedure Go(Route: Text)
    var
        Ctl: Codeunit "CARMCCtl";
        Params: Text;
    begin
        case Route of
            'run':
                R.Run();
            'runmodal':
                R.RunModal();
            'srun':
                Report.Run(Report::"CARMC RQ");
            'smodal':
                Report.RunModal(Report::"CARMC RQ");
            'reqpage':
                begin
                    Params := R.RunRequestPage();
                    Ctl.Add('params:' + Format(Params <> ''));
                    Ctl.Add('mid ' + State());
                end;
            'sreqpage':
                begin
                    Params := Report.RunRequestPage(Report::"CARMC RQ");
                    Ctl.Add('params:' + Format(Params <> ''));
                end;
        end;
    end;

    procedure State(): Text
    begin
        exit(StrSubstNo('num=%1 rows=%2 r=%3', Num, TempRow.Count(), R.State()));
    end;
}

codeunit 69782 "CARMCItem Store"
{
    var
        TempRow: Record "CARMRow" temporary;
        NPC: Report "CARMC NPC";
        SB: Report "CARMC SB";
        SA: Report "CARMC SA";
        XT: Report "CARMC XT";
        Num: Integer;

    procedure Use(Rep: Text)
    begin
        Num := 3;
        TempRow."No." := 1;
        TempRow.Insert();
        case Rep of
            'NPC':
                NPC.Init();
            'SB':
                SB.Init();
            'SA':
                SA.Init();
            'XT':
                XT.Init();
        end;
    end;

    procedure Go(Rep: Text)
    begin
        case Rep of
            'NPC':
                NPC.Run();
            'SB':
                SB.Run();
            'SA':
                SA.Run();
            'XT':
                XT.Run();
        end;
    end;

    procedure State(Rep: Text): Text
    var
        R: Text;
    begin
        case Rep of
            'NPC':
                R := NPC.State();
            'SB':
                R := SB.State();
            'SA':
                R := SA.State();
            'XT':
                R := XT.State();
        end;
        exit(StrSubstNo('num=%1 rows=%2 r=%3', Num, TempRow.Count(), R));
    end;
}
