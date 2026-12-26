// Extensions and subscribers of tests/al-language-xapp-a/HxsXaObjects.al (al-runner issue 8230).
namespace AlLanguage.XappB;

using AlLanguage.XappA;

pageextension 52436 "XB HXS ExtVal Ext" extends "XA HXS ExtVal"
{
    layout
    {
        addlast(Lines)
        {
            field("XB HXS ExtCtl"; Rec.IsHist)
            {
                ApplicationArea = All;

                trigger OnValidate()
                begin
                    RaiseIt();
                end;
            }
        }
    }
}

pageextension 52437 "XB HXS ExtValOpen Ext" extends "XA HXS ExtValOpen"
{
    layout
    {
        addlast(Lines)
        {
            field("XB HXS ExtCtl"; Rec.IsHist)
            {
                ApplicationArea = All;

                trigger OnValidate()
                begin
                    RaiseIt();
                end;
            }
        }
    }
}

pageextension 52438 "XB HXS RowExt Ext" extends "XA HXS RowExt"
{
    trigger OnAfterGetRecord()
    var
        Log: Codeunit "XA HXS Log";
    begin
        Log.Add('XR:' + Format(Rec.Id));
    end;
}

pageextension 52439 "XB HXS CurrExt Ext" extends "XA HXS CurrExt"
{
    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "XA HXS Log";
    begin
        Log.Add('XC:' + Format(Rec.Id));
    end;
}

pageextension 52400 "XB HXS ValModify Ext" extends "XA HXS ValModify"
{
    layout
    {
        modify(HistCtl)
        {
            trigger OnAfterValidate()
            begin
                RaiseIt();
            end;
        }
    }
}

pageextension 52401 "XB HXS OpenExt Ext" extends "XA HXS OpenExt"
{
    trigger OnOpenPage()
    begin
        RaiseIt();
    end;
}

pageextension 52402 "XB HXS ActExt Ext" extends "XA HXS ActExt"
{
    actions
    {
        addlast(Processing)
        {
            action("XB HXS RaiseCtl")
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    RaiseIt();
                end;
            }
        }
    }
}

codeunit 52426 "XB HXS Subscribers"
{
    [EventSubscriber(ObjectType::Page, Page::"XA HXS Val", 'OnOwnEvent', '', false, false)]
    local procedure ValOwn(var Line: Record "XA HXS Line")
    var
        Log: Codeunit "XA HXS Log";
    begin
        Log.Add('Ev:' + Format(Line.Id));
    end;

    [EventSubscriber(ObjectType::Page, Page::"XA HXS Row", 'OnOwnEvent', '', false, false)]
    local procedure RowOwn(var Line: Record "XA HXS Line")
    var
        Log: Codeunit "XA HXS Log";
    begin
        Log.Add('Ev:' + Format(Line.Id));
    end;

    [EventSubscriber(ObjectType::Page, Page::"XA HXS Curr", 'OnOwnEvent', '', false, false)]
    local procedure CurrOwn(var Line: Record "XA HXS Line")
    var
        Log: Codeunit "XA HXS Log";
    begin
        Log.Add('Ev:' + Format(Line.Id));
    end;

    [EventSubscriber(ObjectType::Page, Page::"XA HXS New", 'OnOwnEvent', '', false, false)]
    local procedure NewOwn(var Line: Record "XA HXS Line")
    var
        Log: Codeunit "XA HXS Log";
    begin
        Log.Add('Ev:' + Format(Line.Id));
    end;

    [EventSubscriber(ObjectType::Page, Page::"XA HXS Open", 'OnOwnEvent', '', false, false)]
    local procedure OpenOwn(var Line: Record "XA HXS Line")
    var
        Log: Codeunit "XA HXS Log";
    begin
        Log.Add('Ev:' + Format(Line.Id));
    end;

    [EventSubscriber(ObjectType::Page, Page::"XA HXS Act", 'OnOwnEvent', '', false, false)]
    local procedure ActOwn(var Line: Record "XA HXS Line")
    var
        Log: Codeunit "XA HXS Log";
    begin
        Log.Add('Ev:' + Format(Line.Id));
    end;

    [EventSubscriber(ObjectType::Page, Page::"XA HXS ProcVal", 'OnOwnEvent', '', false, false)]
    local procedure ProcValOwn(var Line: Record "XA HXS Line")
    var
        Log: Codeunit "XA HXS Log";
    begin
        Log.Add('Ev:' + Format(Line.Id));
    end;

    [EventSubscriber(ObjectType::Page, Page::"XA HXS ProcValOpen", 'OnOwnEvent', '', false, false)]
    local procedure ProcValOpenOwn(var Line: Record "XA HXS Line")
    var
        Log: Codeunit "XA HXS Log";
    begin
        Log.Add('Ev:' + Format(Line.Id));
    end;

    [EventSubscriber(ObjectType::Page, Page::"XA HXS ExtVal", 'OnOwnEvent', '', false, false)]
    local procedure ExtValOwn(var Line: Record "XA HXS Line")
    var
        Log: Codeunit "XA HXS Log";
    begin
        Log.Add('Ev:' + Format(Line.Id));
    end;

    [EventSubscriber(ObjectType::Page, Page::"XA HXS ExtValOpen", 'OnOwnEvent', '', false, false)]
    local procedure ExtValOpenOwn(var Line: Record "XA HXS Line")
    var
        Log: Codeunit "XA HXS Log";
    begin
        Log.Add('Ev:' + Format(Line.Id));
    end;

    [EventSubscriber(ObjectType::Page, Page::"XA HXS ValModify", 'OnOwnEvent', '', false, false)]
    local procedure ValModifyOwn(var Line: Record "XA HXS Line")
    var
        Log: Codeunit "XA HXS Log";
    begin
        Log.Add('Ev:' + Format(Line.Id));
    end;

    [EventSubscriber(ObjectType::Page, Page::"XA HXS OpenExt", 'OnOwnEvent', '', false, false)]
    local procedure OpenExtOwn(var Line: Record "XA HXS Line")
    var
        Log: Codeunit "XA HXS Log";
    begin
        Log.Add('Ev:' + Format(Line.Id));
    end;

    [EventSubscriber(ObjectType::Page, Page::"XA HXS ActExt", 'OnOwnEvent', '', false, false)]
    local procedure ActExtOwn(var Line: Record "XA HXS Line")
    var
        Log: Codeunit "XA HXS Log";
    begin
        Log.Add('Ev:' + Format(Line.Id));
    end;

    [EventSubscriber(ObjectType::Page, Page::"XA HXS RowSub", 'OnAfterGetRecordEvent', '', false, false)]
    local procedure RowSubRuns(var Rec: Record "XA HXS Line")
    var
        Log: Codeunit "XA HXS Log";
    begin
        Log.Add('SR:' + Format(Rec.Id));
    end;

    [EventSubscriber(ObjectType::Page, Page::"XA HXS CurrSub", 'OnAfterGetCurrRecordEvent', '', false, false)]
    local procedure CurrSubRuns(var Rec: Record "XA HXS Line")
    var
        Log: Codeunit "XA HXS Log";
    begin
        Log.Add('SC:' + Format(Rec.Id));
    end;
}
