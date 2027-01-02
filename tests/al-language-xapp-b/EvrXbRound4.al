// Publishers and subscribers of codeunit 60398 "EVT EVR Row Access Tests" (al-runner issue 8557).

table 54120 "XB EVR4Tab"
{
    fields
    {
        field(1; Id; Integer) { }
    }
    keys
    {
        key(PK; Id) { }
    }
}

tableextension 54082 "XB EVR4Tab Ext" extends "XB EVR4Tab"
{
    procedure RaiseAll(var Log: Text)
    begin
        OnBiz(Log);
        OnBizLoc(Log);
        OnBizInt(Log);
        OnIntProt(Log);
    end;

    [BusinessEvent(false)]
    procedure OnBiz(var Log: Text)
    begin
    end;

    [BusinessEvent(false)]
    local procedure OnBizLoc(var Log: Text)
    begin
    end;

    [BusinessEvent(true)]
    internal procedure OnBizInt(var Log: Text)
    begin
    end;

    [InternalEvent(true)]
    protected procedure OnIntProt(var Log: Text)
    begin
    end;
}

report 54120 "XB EVR4Rep"
{
    ProcessingOnly = true;
}

reportextension 54123 "XB EVR4Rep Ext" extends "XB EVR4Rep"
{
    procedure RaiseAll(var Log: Text)
    begin
        OnBiz(Log);
        OnBizLoc(Log);
    end;

    [BusinessEvent(false)]
    procedure OnBiz(var Log: Text)
    begin
    end;

    [BusinessEvent(false)]
    local procedure OnBizLoc(var Log: Text)
    begin
    end;
}

reportextension 54124 "XB EVR4BaseRep Ext" extends "Chart of Accounts"
{
    procedure RaiseAll(var Log: Text)
    begin
        OnBiz(Log);
        OnBizLoc(Log);
    end;

    [BusinessEvent(false)]
    procedure OnBiz(var Log: Text)
    begin
    end;

    [BusinessEvent(false)]
    local procedure OnBizLoc(var Log: Text)
    begin
    end;
}

page 54120 "XB EVR4Card"
{
    PageType = Card;
    layout
    {
        area(Content) { }
    }
}

page 54121 "XB EVR4List"
{
    PageType = List;
    layout
    {
        area(Content) { }
    }
}

page 54122 "XB EVR4Part"
{
    PageType = ListPart;
    layout
    {
        area(Content) { }
    }
}

page 54123 "XB EVR4Prev"
{
    PageType = ReportPreview;
    layout
    {
        area(Content) { }
    }
}

page 54124 "XB EVR4Proc"
{
    PageType = ReportProcessingOnly;
    layout
    {
        area(Content) { }
    }
}

page 54125 "XB EVR4Xml"
{
    PageType = XmlPort;
    layout
    {
        area(Content) { }
    }
}

pageextension 54124 "XB EVR4Card Ext" extends "XB EVR4Card"
{
    procedure RaiseAll(var Log: Text)
    begin
        OnBiz(Log);
        OnBizLoc(Log);
    end;

    [BusinessEvent(false)]
    procedure OnBiz(var Log: Text)
    begin
    end;

    [BusinessEvent(false)]
    local procedure OnBizLoc(var Log: Text)
    begin
    end;
}

pageextension 54125 "XB EVR4List Ext" extends "XB EVR4List"
{
    procedure RaiseAll(var Log: Text)
    begin
        OnBiz(Log);
        OnBizLoc(Log);
    end;

    [BusinessEvent(false)]
    procedure OnBiz(var Log: Text)
    begin
    end;

    [BusinessEvent(false)]
    local procedure OnBizLoc(var Log: Text)
    begin
    end;
}

pageextension 54126 "XB EVR4Part Ext" extends "XB EVR4Part"
{
    procedure RaiseAll(var Log: Text)
    begin
        OnBiz(Log);
        OnBizLoc(Log);
    end;

    [BusinessEvent(false)]
    procedure OnBiz(var Log: Text)
    begin
    end;

    [BusinessEvent(false)]
    local procedure OnBizLoc(var Log: Text)
    begin
    end;
}

pageextension 54127 "XB EVR4Prev Ext" extends "XB EVR4Prev"
{
    procedure RaiseAll(var Log: Text)
    begin
        OnBiz(Log);
        OnBizLoc(Log);
    end;

    [IntegrationEvent(false, false)]
    procedure OnBiz(var Log: Text)
    begin
    end;

    [BusinessEvent(false)]
    local procedure OnBizLoc(var Log: Text)
    begin
    end;
}

pageextension 54128 "XB EVR4Proc Ext" extends "XB EVR4Proc"
{
    procedure RaiseAll(var Log: Text)
    begin
        OnBiz(Log);
        OnBizLoc(Log);
    end;

    [IntegrationEvent(false, false)]
    procedure OnBiz(var Log: Text)
    begin
    end;

    [BusinessEvent(false)]
    local procedure OnBizLoc(var Log: Text)
    begin
    end;
}

pageextension 54129 "XB EVR4Xml Ext" extends "XB EVR4Xml"
{
    procedure RaiseAll(var Log: Text)
    begin
        OnBiz(Log);
        OnBizLoc(Log);
    end;

    [IntegrationEvent(false, false)]
    procedure OnBiz(var Log: Text)
    begin
    end;

    [BusinessEvent(false)]
    local procedure OnBizLoc(var Log: Text)
    begin
    end;
}

codeunit 54138 "XB EVR4Plain"
{
    [EventSubscriber(ObjectType::Table, Database::"XB EVR4Tab", 'OnBiz', '', false, false)]
    local procedure Tab_Biz(var Log: Text)
    begin
        Log += '|P.Tab_Biz|';
    end;

    [EventSubscriber(ObjectType::Table, Database::"XB EVR4Tab", 'OnBizLoc', '', true, true)]
    local procedure Tab_BizLoc(var Log: Text)
    begin
        Log += '|P.Tab_BizLoc|';
    end;

    [EventSubscriber(ObjectType::Table, Database::"XB EVR4Tab", 'OnBizInt', '', false, false)]
    local procedure Tab_BizInt(var Log: Text)
    begin
        Log += '|P.Tab_BizInt|';
    end;

    [EventSubscriber(ObjectType::Table, Database::"XB EVR4Tab", 'OnIntProt', '', false, false)]
    local procedure Tab_IntProt(var Log: Text)
    begin
        Log += '|P.Tab_IntProt|';
    end;

    [EventSubscriber(ObjectType::Report, Report::"XB EVR4Rep", 'OnBiz', '', false, false)]
    local procedure Rep_Biz(var Log: Text)
    begin
        Log += '|P.Rep_Biz|';
    end;

    [EventSubscriber(ObjectType::Report, Report::"XB EVR4Rep", 'OnBizLoc', '', true, true)]
    local procedure Rep_BizLoc(var Log: Text)
    begin
        Log += '|P.Rep_BizLoc|';
    end;

    [EventSubscriber(ObjectType::Report, Report::"Chart of Accounts", 'OnBiz', '', false, false)]
    local procedure BaseRep_Biz(var Log: Text)
    begin
        Log += '|P.BaseRep_Biz|';
    end;

    [EventSubscriber(ObjectType::Report, Report::"Chart of Accounts", 'OnBizLoc', '', true, true)]
    local procedure BaseRep_BizLoc(var Log: Text)
    begin
        Log += '|P.BaseRep_BizLoc|';
    end;

    [EventSubscriber(ObjectType::Page, Page::"XB EVR4Card", 'OnBiz', '', false, false)]
    local procedure Card_Biz(var Log: Text)
    begin
        Log += '|P.Card_Biz|';
    end;

    [EventSubscriber(ObjectType::Page, Page::"XB EVR4Card", 'OnBizLoc', '', true, true)]
    local procedure Card_BizLoc(var Log: Text)
    begin
        Log += '|P.Card_BizLoc|';
    end;

    [EventSubscriber(ObjectType::Page, Page::"XB EVR4List", 'OnBiz', '', false, false)]
    local procedure List_Biz(var Log: Text)
    begin
        Log += '|P.List_Biz|';
    end;

    [EventSubscriber(ObjectType::Page, Page::"XB EVR4List", 'OnBizLoc', '', true, true)]
    local procedure List_BizLoc(var Log: Text)
    begin
        Log += '|P.List_BizLoc|';
    end;

    [EventSubscriber(ObjectType::Page, Page::"XB EVR4Part", 'OnBiz', '', false, false)]
    local procedure Part_Biz(var Log: Text)
    begin
        Log += '|P.Part_Biz|';
    end;

    [EventSubscriber(ObjectType::Page, Page::"XB EVR4Part", 'OnBizLoc', '', true, true)]
    local procedure Part_BizLoc(var Log: Text)
    begin
        Log += '|P.Part_BizLoc|';
    end;

    [EventSubscriber(ObjectType::Page, Page::"XB EVR4Prev", 'OnBiz', '', false, false)]
    local procedure Prev_Biz(var Log: Text)
    begin
        Log += '|P.Prev_Biz|';
    end;

    [EventSubscriber(ObjectType::Page, Page::"XB EVR4Prev", 'OnBizLoc', '', true, true)]
    local procedure Prev_BizLoc(var Log: Text)
    begin
        Log += '|P.Prev_BizLoc|';
    end;

    [EventSubscriber(ObjectType::Page, Page::"XB EVR4Proc", 'OnBiz', '', false, false)]
    local procedure Proc_Biz(var Log: Text)
    begin
        Log += '|P.Proc_Biz|';
    end;

    [EventSubscriber(ObjectType::Page, Page::"XB EVR4Proc", 'OnBizLoc', '', true, true)]
    local procedure Proc_BizLoc(var Log: Text)
    begin
        Log += '|P.Proc_BizLoc|';
    end;

    [EventSubscriber(ObjectType::Page, Page::"XB EVR4Xml", 'OnBiz', '', false, false)]
    local procedure Xml_Biz(var Log: Text)
    begin
        Log += '|P.Xml_Biz|';
    end;

    [EventSubscriber(ObjectType::Page, Page::"XB EVR4Xml", 'OnBizLoc', '', true, true)]
    local procedure Xml_BizLoc(var Log: Text)
    begin
        Log += '|P.Xml_BizLoc|';
    end;
}

codeunit 54082 "XB EVR4Single"
{
    SingleInstance = true;

    [EventSubscriber(ObjectType::Table, Database::"XB EVR4Tab", 'OnBiz', '', true, false)]
    local procedure Tab_Biz(var Log: Text)
    begin
        Log += '|S.Tab_Biz|';
    end;

    [EventSubscriber(ObjectType::Table, Database::"XB EVR4Tab", 'OnBizLoc', '', false, true)]
    local procedure Tab_BizLoc(var Log: Text)
    begin
        Log += '|S.Tab_BizLoc|';
    end;

    [EventSubscriber(ObjectType::Table, Database::"XB EVR4Tab", 'OnBizInt', '', false, false)]
    local procedure Tab_BizInt(var Log: Text)
    begin
        Log += '|S.Tab_BizInt|';
    end;

    [EventSubscriber(ObjectType::Table, Database::"XB EVR4Tab", 'OnIntProt', '', false, false)]
    local procedure Tab_IntProt(var Log: Text)
    begin
        Log += '|S.Tab_IntProt|';
    end;

    [EventSubscriber(ObjectType::Report, Report::"XB EVR4Rep", 'OnBiz', '', true, false)]
    local procedure Rep_Biz(var Log: Text)
    begin
        Log += '|S.Rep_Biz|';
    end;

    [EventSubscriber(ObjectType::Report, Report::"XB EVR4Rep", 'OnBizLoc', '', false, true)]
    local procedure Rep_BizLoc(var Log: Text)
    begin
        Log += '|S.Rep_BizLoc|';
    end;

    [EventSubscriber(ObjectType::Report, Report::"Chart of Accounts", 'OnBiz', '', true, false)]
    local procedure BaseRep_Biz(var Log: Text)
    begin
        Log += '|S.BaseRep_Biz|';
    end;

    [EventSubscriber(ObjectType::Report, Report::"Chart of Accounts", 'OnBizLoc', '', false, true)]
    local procedure BaseRep_BizLoc(var Log: Text)
    begin
        Log += '|S.BaseRep_BizLoc|';
    end;

    [EventSubscriber(ObjectType::Page, Page::"XB EVR4Card", 'OnBiz', '', true, false)]
    local procedure Card_Biz(var Log: Text)
    begin
        Log += '|S.Card_Biz|';
    end;

    [EventSubscriber(ObjectType::Page, Page::"XB EVR4Card", 'OnBizLoc', '', false, true)]
    local procedure Card_BizLoc(var Log: Text)
    begin
        Log += '|S.Card_BizLoc|';
    end;

    [EventSubscriber(ObjectType::Page, Page::"XB EVR4List", 'OnBiz', '', true, false)]
    local procedure List_Biz(var Log: Text)
    begin
        Log += '|S.List_Biz|';
    end;

    [EventSubscriber(ObjectType::Page, Page::"XB EVR4List", 'OnBizLoc', '', false, true)]
    local procedure List_BizLoc(var Log: Text)
    begin
        Log += '|S.List_BizLoc|';
    end;

    [EventSubscriber(ObjectType::Page, Page::"XB EVR4Part", 'OnBiz', '', true, false)]
    local procedure Part_Biz(var Log: Text)
    begin
        Log += '|S.Part_Biz|';
    end;

    [EventSubscriber(ObjectType::Page, Page::"XB EVR4Part", 'OnBizLoc', '', false, true)]
    local procedure Part_BizLoc(var Log: Text)
    begin
        Log += '|S.Part_BizLoc|';
    end;

    [EventSubscriber(ObjectType::Page, Page::"XB EVR4Prev", 'OnBiz', '', true, false)]
    local procedure Prev_Biz(var Log: Text)
    begin
        Log += '|S.Prev_Biz|';
    end;

    [EventSubscriber(ObjectType::Page, Page::"XB EVR4Prev", 'OnBizLoc', '', false, true)]
    local procedure Prev_BizLoc(var Log: Text)
    begin
        Log += '|S.Prev_BizLoc|';
    end;

    [EventSubscriber(ObjectType::Page, Page::"XB EVR4Proc", 'OnBiz', '', true, false)]
    local procedure Proc_Biz(var Log: Text)
    begin
        Log += '|S.Proc_Biz|';
    end;

    [EventSubscriber(ObjectType::Page, Page::"XB EVR4Proc", 'OnBizLoc', '', false, true)]
    local procedure Proc_BizLoc(var Log: Text)
    begin
        Log += '|S.Proc_BizLoc|';
    end;

    [EventSubscriber(ObjectType::Page, Page::"XB EVR4Xml", 'OnBiz', '', true, false)]
    local procedure Xml_Biz(var Log: Text)
    begin
        Log += '|S.Xml_Biz|';
    end;

    [EventSubscriber(ObjectType::Page, Page::"XB EVR4Xml", 'OnBizLoc', '', false, true)]
    local procedure Xml_BizLoc(var Log: Text)
    begin
        Log += '|S.Xml_BizLoc|';
    end;
}

codeunit 54136 "XB EVR4Manual"
{
    EventSubscriberInstance = Manual;

    [EventSubscriber(ObjectType::Table, Database::"XB EVR4Tab", 'OnBiz', '', false, true)]
    local procedure Tab_Biz(var Log: Text)
    begin
        Log += '|M.Tab_Biz|';
    end;

    [EventSubscriber(ObjectType::Table, Database::"XB EVR4Tab", 'OnBizLoc', '', true, false)]
    local procedure Tab_BizLoc(var Log: Text)
    begin
        Log += '|M.Tab_BizLoc|';
    end;

    [EventSubscriber(ObjectType::Table, Database::"XB EVR4Tab", 'OnBizInt', '', false, false)]
    local procedure Tab_BizInt(var Log: Text)
    begin
        Log += '|M.Tab_BizInt|';
    end;

    [EventSubscriber(ObjectType::Table, Database::"XB EVR4Tab", 'OnIntProt', '', false, false)]
    local procedure Tab_IntProt(var Log: Text)
    begin
        Log += '|M.Tab_IntProt|';
    end;

    [EventSubscriber(ObjectType::Report, Report::"XB EVR4Rep", 'OnBiz', '', false, true)]
    local procedure Rep_Biz(var Log: Text)
    begin
        Log += '|M.Rep_Biz|';
    end;

    [EventSubscriber(ObjectType::Report, Report::"XB EVR4Rep", 'OnBizLoc', '', true, false)]
    local procedure Rep_BizLoc(var Log: Text)
    begin
        Log += '|M.Rep_BizLoc|';
    end;

    [EventSubscriber(ObjectType::Report, Report::"Chart of Accounts", 'OnBiz', '', false, true)]
    local procedure BaseRep_Biz(var Log: Text)
    begin
        Log += '|M.BaseRep_Biz|';
    end;

    [EventSubscriber(ObjectType::Report, Report::"Chart of Accounts", 'OnBizLoc', '', true, false)]
    local procedure BaseRep_BizLoc(var Log: Text)
    begin
        Log += '|M.BaseRep_BizLoc|';
    end;

    [EventSubscriber(ObjectType::Page, Page::"XB EVR4Card", 'OnBiz', '', false, true)]
    local procedure Card_Biz(var Log: Text)
    begin
        Log += '|M.Card_Biz|';
    end;

    [EventSubscriber(ObjectType::Page, Page::"XB EVR4Card", 'OnBizLoc', '', true, false)]
    local procedure Card_BizLoc(var Log: Text)
    begin
        Log += '|M.Card_BizLoc|';
    end;

    [EventSubscriber(ObjectType::Page, Page::"XB EVR4List", 'OnBiz', '', false, true)]
    local procedure List_Biz(var Log: Text)
    begin
        Log += '|M.List_Biz|';
    end;

    [EventSubscriber(ObjectType::Page, Page::"XB EVR4List", 'OnBizLoc', '', true, false)]
    local procedure List_BizLoc(var Log: Text)
    begin
        Log += '|M.List_BizLoc|';
    end;

    [EventSubscriber(ObjectType::Page, Page::"XB EVR4Part", 'OnBiz', '', false, true)]
    local procedure Part_Biz(var Log: Text)
    begin
        Log += '|M.Part_Biz|';
    end;

    [EventSubscriber(ObjectType::Page, Page::"XB EVR4Part", 'OnBizLoc', '', true, false)]
    local procedure Part_BizLoc(var Log: Text)
    begin
        Log += '|M.Part_BizLoc|';
    end;

    [EventSubscriber(ObjectType::Page, Page::"XB EVR4Prev", 'OnBiz', '', false, true)]
    local procedure Prev_Biz(var Log: Text)
    begin
        Log += '|M.Prev_Biz|';
    end;

    [EventSubscriber(ObjectType::Page, Page::"XB EVR4Prev", 'OnBizLoc', '', true, false)]
    local procedure Prev_BizLoc(var Log: Text)
    begin
        Log += '|M.Prev_BizLoc|';
    end;

    [EventSubscriber(ObjectType::Page, Page::"XB EVR4Proc", 'OnBiz', '', false, true)]
    local procedure Proc_Biz(var Log: Text)
    begin
        Log += '|M.Proc_Biz|';
    end;

    [EventSubscriber(ObjectType::Page, Page::"XB EVR4Proc", 'OnBizLoc', '', true, false)]
    local procedure Proc_BizLoc(var Log: Text)
    begin
        Log += '|M.Proc_BizLoc|';
    end;

    [EventSubscriber(ObjectType::Page, Page::"XB EVR4Xml", 'OnBiz', '', false, true)]
    local procedure Xml_Biz(var Log: Text)
    begin
        Log += '|M.Xml_Biz|';
    end;

    [EventSubscriber(ObjectType::Page, Page::"XB EVR4Xml", 'OnBizLoc', '', true, false)]
    local procedure Xml_BizLoc(var Log: Text)
    begin
        Log += '|M.Xml_BizLoc|';
    end;
}

codeunit 54137 "XB EVR4ManualSingle"
{
    EventSubscriberInstance = Manual;
    SingleInstance = true;

    [EventSubscriber(ObjectType::Table, Database::"XB EVR4Tab", 'OnBiz', '', true, true)]
    local procedure Tab_Biz(var Log: Text)
    begin
        Log += '|MS.Tab_Biz|';
    end;

    [EventSubscriber(ObjectType::Table, Database::"XB EVR4Tab", 'OnBizLoc', '', false, false)]
    local procedure Tab_BizLoc(var Log: Text)
    begin
        Log += '|MS.Tab_BizLoc|';
    end;

    [EventSubscriber(ObjectType::Table, Database::"XB EVR4Tab", 'OnBizInt', '', false, false)]
    local procedure Tab_BizInt(var Log: Text)
    begin
        Log += '|MS.Tab_BizInt|';
    end;

    [EventSubscriber(ObjectType::Table, Database::"XB EVR4Tab", 'OnIntProt', '', false, false)]
    local procedure Tab_IntProt(var Log: Text)
    begin
        Log += '|MS.Tab_IntProt|';
    end;

    [EventSubscriber(ObjectType::Report, Report::"XB EVR4Rep", 'OnBiz', '', true, true)]
    local procedure Rep_Biz(var Log: Text)
    begin
        Log += '|MS.Rep_Biz|';
    end;

    [EventSubscriber(ObjectType::Report, Report::"XB EVR4Rep", 'OnBizLoc', '', false, false)]
    local procedure Rep_BizLoc(var Log: Text)
    begin
        Log += '|MS.Rep_BizLoc|';
    end;

    [EventSubscriber(ObjectType::Report, Report::"Chart of Accounts", 'OnBiz', '', true, true)]
    local procedure BaseRep_Biz(var Log: Text)
    begin
        Log += '|MS.BaseRep_Biz|';
    end;

    [EventSubscriber(ObjectType::Report, Report::"Chart of Accounts", 'OnBizLoc', '', false, false)]
    local procedure BaseRep_BizLoc(var Log: Text)
    begin
        Log += '|MS.BaseRep_BizLoc|';
    end;

    [EventSubscriber(ObjectType::Page, Page::"XB EVR4Card", 'OnBiz', '', true, true)]
    local procedure Card_Biz(var Log: Text)
    begin
        Log += '|MS.Card_Biz|';
    end;

    [EventSubscriber(ObjectType::Page, Page::"XB EVR4Card", 'OnBizLoc', '', false, false)]
    local procedure Card_BizLoc(var Log: Text)
    begin
        Log += '|MS.Card_BizLoc|';
    end;

    [EventSubscriber(ObjectType::Page, Page::"XB EVR4List", 'OnBiz', '', true, true)]
    local procedure List_Biz(var Log: Text)
    begin
        Log += '|MS.List_Biz|';
    end;

    [EventSubscriber(ObjectType::Page, Page::"XB EVR4List", 'OnBizLoc', '', false, false)]
    local procedure List_BizLoc(var Log: Text)
    begin
        Log += '|MS.List_BizLoc|';
    end;

    [EventSubscriber(ObjectType::Page, Page::"XB EVR4Part", 'OnBiz', '', true, true)]
    local procedure Part_Biz(var Log: Text)
    begin
        Log += '|MS.Part_Biz|';
    end;

    [EventSubscriber(ObjectType::Page, Page::"XB EVR4Part", 'OnBizLoc', '', false, false)]
    local procedure Part_BizLoc(var Log: Text)
    begin
        Log += '|MS.Part_BizLoc|';
    end;

    [EventSubscriber(ObjectType::Page, Page::"XB EVR4Prev", 'OnBiz', '', true, true)]
    local procedure Prev_Biz(var Log: Text)
    begin
        Log += '|MS.Prev_Biz|';
    end;

    [EventSubscriber(ObjectType::Page, Page::"XB EVR4Prev", 'OnBizLoc', '', false, false)]
    local procedure Prev_BizLoc(var Log: Text)
    begin
        Log += '|MS.Prev_BizLoc|';
    end;

    [EventSubscriber(ObjectType::Page, Page::"XB EVR4Proc", 'OnBiz', '', true, true)]
    local procedure Proc_Biz(var Log: Text)
    begin
        Log += '|MS.Proc_Biz|';
    end;

    [EventSubscriber(ObjectType::Page, Page::"XB EVR4Proc", 'OnBizLoc', '', false, false)]
    local procedure Proc_BizLoc(var Log: Text)
    begin
        Log += '|MS.Proc_BizLoc|';
    end;

    [EventSubscriber(ObjectType::Page, Page::"XB EVR4Xml", 'OnBiz', '', true, true)]
    local procedure Xml_Biz(var Log: Text)
    begin
        Log += '|MS.Xml_Biz|';
    end;

    [EventSubscriber(ObjectType::Page, Page::"XB EVR4Xml", 'OnBizLoc', '', false, false)]
    local procedure Xml_BizLoc(var Log: Text)
    begin
        Log += '|MS.Xml_BizLoc|';
    end;
}
