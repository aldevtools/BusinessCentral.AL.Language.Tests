// Fixtures of ClearAllRunningReportTests.al.
// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/system/system-clearall-method

table 67030 "CARRRow"
{
    fields { field(1; "No."; Integer) { } }
    keys { key(PK; "No.") { Clustered = true; } }
}

interface "CARRClearer"
{
    procedure DoClear();
    procedure CallStore();
}

codeunit 67072 "CARRCtl"
{
    SingleInstance = true;

    var
        Clearer: Interface "CARRClearer";
        ActAt: Text;
        Touch: Text;
        OuterAt: Text;
        Log: Text;
        Acted: Boolean;
        Touched: Boolean;

    procedure Start(NewClearer: Interface "CARRClearer"; NewActAt: Text; NewTouch: Text)
    begin
        Clearer := NewClearer;
        ActAt := NewActAt;
        Touch := NewTouch;
        OuterAt := '';
        Log := '';
        Acted := false;
        Touched := false;
    end;

    procedure SetOuter(NewOuterAt: Text)
    begin
        OuterAt := NewOuterAt;
    end;

    procedure Outer(): Text
    begin
        exit(OuterAt);
    end;

    procedure GetClearer(): Interface "CARRClearer"
    begin
        exit(Clearer);
    end;

    procedure Add(Msg: Text)
    begin
        Log += Msg + ';';
    end;

    procedure Read(): Text
    begin
        exit(Log);
    end;

    procedure Take(Name: Text): Boolean
    begin
        if (ActAt <> Name) or Acted then
            exit(false);
        Acted := true;
        exit(true);
    end;

    procedure Disarm()
    begin
        ActAt := '';
        OuterAt := '';
        Touched := true;
    end;

    procedure SetActed()
    begin
        Acted := true;
    end;

    procedure TouchDue(): Text
    begin
        if (not Acted) or Touched then
            exit('');
        Touched := true;
        exit(Touch);
    end;
}

codeunit 67074 "CARRPublisher"
{
    procedure Raise(Clearer: Interface "CARRClearer")
    begin
        OnHit(Clearer);
    end;

    [IntegrationEvent(false, false)]
    local procedure OnHit(Clearer: Interface "CARRClearer")
    begin
    end;
}

codeunit 67075 "CARRSubscriber"
{
    [EventSubscriber(ObjectType::Codeunit, Codeunit::"CARRPublisher", OnHit, '', false, false)]
    local procedure HandleHit(Clearer: Interface "CARRClearer")
    begin
        Clearer.DoClear();
    end;
}

report 67025 "CARRReport"
{
    ProcessingOnly = true;

    dataset
    {
        dataitem(Row; "CARRRow")
        {
            trigger OnPreDataItem()
            begin
                Hook('OnPreDataItem');
            end;

            trigger OnAfterGetRecord()
            begin
                Hook('OnAfterGetRecord');
            end;

            trigger OnPostDataItem()
            begin
                Hook('OnPostDataItem');
            end;
        }
    }

    requestpage
    {
        layout
        {
            area(Content)
            {
            }
        }
    }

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
        TempOwn: Record "CARRRow" temporary;
        Num: Integer;
        IsOuter: Boolean;

    local procedure Hook(Name: Text)
    var
        Ctl: Codeunit "CARRCtl";
        Pub: Codeunit "CARRPublisher";
        Clearer: Interface "CARRClearer";
    begin
        if IsOuter then begin
            Ctl.Add('A.' + Name);
            if Ctl.Outer() = Name then begin
                Ctl.SetOuter('');
                Clearer := Ctl.GetClearer();
                Clearer.CallStore();
                Ctl.Add('A.after=' + Format(Num) + '/' + Format(TempOwn.Count()));
            end;
            exit;
        end;
        Ctl.Add(Name + '=' + Format(Num));
        DoTouch();
        if (Name = 'OnAfterGetRecord') then
            if Ctl.Take('sub') then begin
                Pub.Raise(Ctl.GetClearer());
                DoTouch();
                Ctl.Add('sub:after=' + Format(Num));
            end;
        if (Name = 'OnPostReport') then
            if Ctl.Take('subpost') then begin
                Pub.Raise(Ctl.GetClearer());
                Ctl.Add('sub:after=' + Format(Num));
            end;
        if Ctl.Take(Name) then begin
            Clearer := Ctl.GetClearer();
            Clearer.DoClear();
            DoTouch();
            Ctl.Add(Name + ':after=' + Format(Num));
        end;
    end;

    procedure DoTouch()
    var
        Ctl: Codeunit "CARRCtl";
    begin
        case Ctl.TouchDue() of
            'read':
                Ctl.Add('read[' + Format(TempOwn."No.") + ']');
            'count':
                Ctl.Add('count[' + Format(TempOwn.Count()) + ']');
        end;
    end;

    procedure InHandler()
    var
        Ctl: Codeunit "CARRCtl";
    begin
        Ctl.Add('handler.num=' + Format(Num));
        DoTouch();
    end;

    procedure MakeOuter()
    begin
        IsOuter := true;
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

    procedure CallBack()
    begin
        Num := 7;
        Hook('proc');
    end;

    procedure CallBackValue(): Integer
    begin
        Num := 7;
        Hook('proc');
        exit(Num);
    end;

    procedure CallBackLeave(Leave: Boolean)
    begin
        Num := 7;
        Hook('proc');
        if Leave then
            exit;
        Num := 8;
    end;
}

codeunit 67132 "CARRStore"
{
    var
        TempRow: Record "CARRRow" temporary;
        Rep: Report "CARRReport";
        Num: Integer;

    procedure Prime(WithRows: Boolean)
    begin
        Num := 3;
        if WithRows then begin
            TempRow."No." := 1;
            TempRow.Insert();
            TempRow."No." := 2;
            TempRow.Insert();
        end;
    end;

    procedure Use(WithRows: Boolean)
    begin
        Rep.SetNum(5);
        if WithRows then
            Rep.AddRow(1);
    end;

    procedure Go(Kind: Text)
    var
        Ctl: Codeunit "CARRCtl";
    begin
        case Kind of
            'runmodal':
                Rep.RunModal();
            'run':
                Rep.Run();
            'reqpage':
                Ctl.Add('returned[' + Format(Rep.RunRequestPage() <> '') + ']');
            'proc':
                Rep.CallBack();
            'procvalue':
                Rep.CallBackValue();
            'procexit':
                Rep.CallBackLeave(true);
            'silent':
                begin
                    Rep.UseRequestPage(false);
                    Rep.Run();
                end;
        end;
        Ctl.Add('returned');
    end;

    procedure State(): Text
    begin
        exit(StrSubstNo('num=%1 rows=%2 r=%3', Num, TempRow.Count(), Rep.State()));
    end;
}
