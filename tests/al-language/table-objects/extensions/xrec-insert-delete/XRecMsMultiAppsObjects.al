// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-table-ext-object
// Scope: in-scope
// Main-app objects of XRecMsMultiAppsTests.al (al-runner issues 6924, 9180, 9206): the main app's table extensions of XApp A's
// "XA XRM Multi3" and "XA XRM Multi4" and of Base Application's Standard Text (four extensions: B, C, D and this app), Warehouse
// Class (two extensions: B and this app) and Special Equipment (three extensions: B, D and this app), subscribers and card pages.
// They log into "XA XRM Log" of XApp A. The main app's extensions write in OnBeforeInsert and OnBeforeDelete in the modes
// extwrite (Name or Description), assign (xRec := Rec) and xwrite (xRec.Name or xRec.Description).

tableextension 81770 "LT XRM StdText Ext" extends "Standard Text"
{
    trigger OnBeforeInsert()
    begin
        WriteStep();
        LogTrigger('M.S.BI');
    end;

    trigger OnInsert()
    begin
        LogTrigger('M.S.I');
    end;

    trigger OnAfterInsert()
    begin
        LogTrigger('M.S.AI');
    end;

    trigger OnBeforeDelete()
    begin
        WriteStep();
        LogTrigger('M.S.BD');
    end;

    trigger OnDelete()
    begin
        LogTrigger('M.S.D');
    end;

    trigger OnAfterDelete()
    begin
        LogTrigger('M.S.AD');
    end;

    local procedure WriteStep()
    var
        Log: Codeunit "XA XRM Log";
    begin
        case Log.GetMode() of
            'extwrite':
                Description := 'EXTW';
            'assign':
                xRec := Rec;
            'xwrite':
                xRec.Description := 'XW';
        end;
    end;

    local procedure LocalXRec(): Text
    var
        Log: Codeunit "XA XRM Log";
    begin
        exit(Log.Fmt(xRec.Code, xRec.Description, ''));
    end;

    local procedure LogTrigger(TriggerName: Text)
    var
        Log: Codeunit "XA XRM Log";
        Line: Text;
        Group: Integer;
    begin
        Line := TriggerName + ' r=' + Log.Fmt(Code, Description, '') + ' x=' + Log.Fmt(xRec.Code, xRec.Description, '') + ' lp=' + LocalXRec();
        case Log.GetMode() of
            'sid', 'assign':
                Line += ' xs0=' + Format(IsNullGuid(xRec.SystemId)) + ' rs0=' + Format(IsNullGuid(SystemId)) + ' se=' + Format(xRec.SystemId = SystemId) +
                    ' sref=' + Format(xRec.SystemId = Log.GetRef());
            'filters':
                begin
                    Line += ' xf=[' + xRec.GetFilters() + '] rf=[' + GetFilters() + '] xk=' + xRec.CurrentKey() + ' rk=' + CurrentKey() +
                        ' xa=' + Format(xRec.Ascending()) + ' ra=' + Format(Ascending()) + ' xg=' + Format(xRec.FilterGroup()) + ' rg=' + Format(FilterGroup());
                    Group := xRec.FilterGroup();
                    xRec.FilterGroup(2);
                    Line += ' x2=[' + xRec.GetFilters() + ']';
                    xRec.FilterGroup(Group);
                end;
            'count':
                Line += ' xc=' + Format(xRec.Count()) + ' rc=' + Format(Count());
        end;
        Log.Add(Line);
    end;
}

tableextension 81771 "LT XRM Multi3 Ext" extends "XA XRM Multi3"
{
    trigger OnBeforeInsert()
    begin
        WriteStep();
        LogTrigger('M.3.BI');
    end;

    trigger OnInsert()
    begin
        LogTrigger('M.3.I');
    end;

    trigger OnAfterInsert()
    begin
        LogTrigger('M.3.AI');
    end;

    trigger OnBeforeDelete()
    begin
        WriteStep();
        LogTrigger('M.3.BD');
    end;

    trigger OnDelete()
    begin
        LogTrigger('M.3.D');
    end;

    trigger OnAfterDelete()
    begin
        LogTrigger('M.3.AD');
    end;

    local procedure WriteStep()
    var
        Log: Codeunit "XA XRM Log";
    begin
        case Log.GetMode() of
            'extwrite':
                Name := 'EXTW';
            'assign':
                xRec := Rec;
            'xwrite':
                xRec.Name := 'XW';
        end;
    end;

    local procedure LocalXRec(): Text
    var
        Log: Codeunit "XA XRM Log";
    begin
        exit(Log.Fmt(Format(xRec."Entry No."), Format(xRec.Serial), xRec.Name));
    end;

    local procedure LogTrigger(TriggerName: Text)
    var
        Log: Codeunit "XA XRM Log";
        Line: Text;
        Group: Integer;
    begin
        Line := TriggerName + ' r=' + Log.Fmt(Format("Entry No."), Format(Serial), Name) + ' x=' + Log.Fmt(Format(xRec."Entry No."), Format(xRec.Serial), xRec.Name) + ' lp=' + LocalXRec() + ' rp=' + ReadXRec();
        case Log.GetMode() of
            'sid', 'assign':
                Line += ' xs0=' + Format(IsNullGuid(xRec.SystemId)) + ' rs0=' + Format(IsNullGuid(SystemId)) + ' se=' + Format(xRec.SystemId = SystemId) +
                    ' sref=' + Format(xRec.SystemId = Log.GetRef());
            'filters':
                begin
                    Line += ' xf=[' + xRec.GetFilters() + '] rf=[' + GetFilters() + '] xk=' + xRec.CurrentKey() + ' rk=' + CurrentKey() +
                        ' xa=' + Format(xRec.Ascending()) + ' ra=' + Format(Ascending()) + ' xg=' + Format(xRec.FilterGroup()) + ' rg=' + Format(FilterGroup());
                    Group := xRec.FilterGroup();
                    xRec.FilterGroup(2);
                    Line += ' x2=[' + xRec.GetFilters() + ']';
                    xRec.FilterGroup(Group);
                end;
            'count':
                Line += ' xc=' + Format(xRec.Count()) + ' rc=' + Format(Count());
        end;
        Log.Add(Line);
    end;
}

tableextension 81772 "LT XRM Multi4 Ext" extends "XA XRM Multi4"
{
    trigger OnBeforeInsert()
    begin
        WriteStep();
        LogTrigger('M.4.BI');
    end;

    trigger OnInsert()
    begin
        LogTrigger('M.4.I');
    end;

    trigger OnAfterInsert()
    begin
        LogTrigger('M.4.AI');
    end;

    trigger OnBeforeDelete()
    begin
        WriteStep();
        LogTrigger('M.4.BD');
    end;

    trigger OnDelete()
    begin
        LogTrigger('M.4.D');
    end;

    trigger OnAfterDelete()
    begin
        LogTrigger('M.4.AD');
    end;

    local procedure WriteStep()
    var
        Log: Codeunit "XA XRM Log";
    begin
        case Log.GetMode() of
            'extwrite':
                Name := 'EXTW';
            'assign':
                xRec := Rec;
            'xwrite':
                xRec.Name := 'XW';
        end;
    end;

    local procedure LocalXRec(): Text
    var
        Log: Codeunit "XA XRM Log";
    begin
        exit(Log.Fmt(Format(xRec."Entry No."), Format(xRec.Serial), xRec.Name));
    end;

    local procedure LogTrigger(TriggerName: Text)
    var
        Log: Codeunit "XA XRM Log";
        Line: Text;
        Group: Integer;
    begin
        Line := TriggerName + ' r=' + Log.Fmt(Format("Entry No."), Format(Serial), Name) + ' x=' + Log.Fmt(Format(xRec."Entry No."), Format(xRec.Serial), xRec.Name) + ' lp=' + LocalXRec() + ' rp=' + ReadXRec();
        case Log.GetMode() of
            'sid', 'assign':
                Line += ' xs0=' + Format(IsNullGuid(xRec.SystemId)) + ' rs0=' + Format(IsNullGuid(SystemId)) + ' se=' + Format(xRec.SystemId = SystemId) +
                    ' sref=' + Format(xRec.SystemId = Log.GetRef());
            'filters':
                begin
                    Line += ' xf=[' + xRec.GetFilters() + '] rf=[' + GetFilters() + '] xk=' + xRec.CurrentKey() + ' rk=' + CurrentKey() +
                        ' xa=' + Format(xRec.Ascending()) + ' ra=' + Format(Ascending()) + ' xg=' + Format(xRec.FilterGroup()) + ' rg=' + Format(FilterGroup());
                    Group := xRec.FilterGroup();
                    xRec.FilterGroup(2);
                    Line += ' x2=[' + xRec.GetFilters() + ']';
                    xRec.FilterGroup(Group);
                end;
            'count':
                Line += ' xc=' + Format(xRec.Count()) + ' rc=' + Format(Count());
        end;
        Log.Add(Line);
    end;
}

tableextension 81777 "LT XRM WhseClass Ext" extends "Warehouse Class"
{
    trigger OnBeforeInsert()
    begin
        WriteStep();
        LogTrigger('M.W.BI');
    end;

    trigger OnInsert()
    begin
        LogTrigger('M.W.I');
    end;

    trigger OnAfterInsert()
    begin
        LogTrigger('M.W.AI');
    end;

    trigger OnBeforeDelete()
    begin
        WriteStep();
        LogTrigger('M.W.BD');
    end;

    trigger OnDelete()
    begin
        LogTrigger('M.W.D');
    end;

    trigger OnAfterDelete()
    begin
        LogTrigger('M.W.AD');
    end;

    local procedure WriteStep()
    var
        Log: Codeunit "XA XRM Log";
    begin
        case Log.GetMode() of
            'extwrite':
                Description := 'EXTW';
            'assign':
                xRec := Rec;
            'xwrite':
                xRec.Description := 'XW';
        end;
    end;

    local procedure LocalXRec(): Text
    var
        Log: Codeunit "XA XRM Log";
    begin
        exit(Log.Fmt(xRec.Code, xRec.Description, ''));
    end;

    local procedure LogTrigger(TriggerName: Text)
    var
        Log: Codeunit "XA XRM Log";
        Line: Text;
        Group: Integer;
    begin
        Line := TriggerName + ' r=' + Log.Fmt(Code, Description, '') + ' x=' + Log.Fmt(xRec.Code, xRec.Description, '') + ' lp=' + LocalXRec();
        case Log.GetMode() of
            'sid', 'assign':
                Line += ' xs0=' + Format(IsNullGuid(xRec.SystemId)) + ' rs0=' + Format(IsNullGuid(SystemId)) + ' se=' + Format(xRec.SystemId = SystemId) +
                    ' sref=' + Format(xRec.SystemId = Log.GetRef());
            'filters':
                begin
                    Line += ' xf=[' + xRec.GetFilters() + '] rf=[' + GetFilters() + '] xk=' + xRec.CurrentKey() + ' rk=' + CurrentKey() +
                        ' xa=' + Format(xRec.Ascending()) + ' ra=' + Format(Ascending()) + ' xg=' + Format(xRec.FilterGroup()) + ' rg=' + Format(FilterGroup());
                    Group := xRec.FilterGroup();
                    xRec.FilterGroup(2);
                    Line += ' x2=[' + xRec.GetFilters() + ']';
                    xRec.FilterGroup(Group);
                end;
            'count':
                Line += ' xc=' + Format(xRec.Count()) + ' rc=' + Format(Count());
        end;
        Log.Add(Line);
    end;
}

tableextension 81778 "LT XRM SpecEquip Ext" extends "Special Equipment"
{
    trigger OnBeforeInsert()
    begin
        WriteStep();
        LogTrigger('M.Q.BI');
    end;

    trigger OnInsert()
    begin
        LogTrigger('M.Q.I');
    end;

    trigger OnAfterInsert()
    begin
        LogTrigger('M.Q.AI');
    end;

    trigger OnBeforeDelete()
    begin
        WriteStep();
        LogTrigger('M.Q.BD');
    end;

    trigger OnDelete()
    begin
        LogTrigger('M.Q.D');
    end;

    trigger OnAfterDelete()
    begin
        LogTrigger('M.Q.AD');
    end;

    local procedure WriteStep()
    var
        Log: Codeunit "XA XRM Log";
    begin
        case Log.GetMode() of
            'extwrite':
                Description := 'EXTW';
            'assign':
                xRec := Rec;
            'xwrite':
                xRec.Description := 'XW';
        end;
    end;

    local procedure LocalXRec(): Text
    var
        Log: Codeunit "XA XRM Log";
    begin
        exit(Log.Fmt(xRec.Code, xRec.Description, ''));
    end;

    local procedure LogTrigger(TriggerName: Text)
    var
        Log: Codeunit "XA XRM Log";
        Line: Text;
        Group: Integer;
    begin
        Line := TriggerName + ' r=' + Log.Fmt(Code, Description, '') + ' x=' + Log.Fmt(xRec.Code, xRec.Description, '') + ' lp=' + LocalXRec();
        case Log.GetMode() of
            'sid', 'assign':
                Line += ' xs0=' + Format(IsNullGuid(xRec.SystemId)) + ' rs0=' + Format(IsNullGuid(SystemId)) + ' se=' + Format(xRec.SystemId = SystemId) +
                    ' sref=' + Format(xRec.SystemId = Log.GetRef());
            'filters':
                begin
                    Line += ' xf=[' + xRec.GetFilters() + '] rf=[' + GetFilters() + '] xk=' + xRec.CurrentKey() + ' rk=' + CurrentKey() +
                        ' xa=' + Format(xRec.Ascending()) + ' ra=' + Format(Ascending()) + ' xg=' + Format(xRec.FilterGroup()) + ' rg=' + Format(FilterGroup());
                    Group := xRec.FilterGroup();
                    xRec.FilterGroup(2);
                    Line += ' x2=[' + xRec.GetFilters() + ']';
                    xRec.FilterGroup(Group);
                end;
            'count':
                Line += ' xc=' + Format(xRec.Count()) + ' rc=' + Format(Count());
        end;
        Log.Add(Line);
    end;
}

page 81774 "LT XRM StdText Card"
{
    PageType = Card;
    SourceTable = "Standard Text";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field("Code"; Rec."Code") { ApplicationArea = All; }
            field(Description; Rec.Description) { ApplicationArea = All; }
        }
    }
}

page 81775 "LT XRM Multi4 Card"
{
    PageType = Card;
    SourceTable = "XA XRM Multi4";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field("Entry No."; Rec."Entry No.") { ApplicationArea = All; }
            field(Serial; Rec.Serial) { ApplicationArea = All; }
            field(Name; Rec.Name) { ApplicationArea = All; }
        }
    }
}

page 81765 "LT XRM WhseClass Card"
{
    PageType = Card;
    SourceTable = "Warehouse Class";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field("Code"; Rec."Code") { ApplicationArea = All; }
            field(Description; Rec.Description) { ApplicationArea = All; }
        }
    }
}

page 81766 "LT XRM SpecEquip Card"
{
    PageType = Card;
    SourceTable = "Special Equipment";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field("Code"; Rec."Code") { ApplicationArea = All; }
            field(Description; Rec.Description) { ApplicationArea = All; }
        }
    }
}

tableextension 81810 "LT XRM XA Order Ext" extends "XA XRM Order"
{
    trigger OnBeforeInsert()
    begin
        LogTrigger('L.BI');
    end;

    trigger OnInsert()
    begin
        LogTrigger('L.I');
    end;

    trigger OnAfterInsert()
    begin
        LogTrigger('L.AI');
    end;

    trigger OnBeforeDelete()
    begin
        LogTrigger('L.BD');
    end;

    trigger OnDelete()
    begin
        LogTrigger('L.D');
    end;

    trigger OnAfterDelete()
    begin
        LogTrigger('L.AD');
    end;

    local procedure LogTrigger(TriggerName: Text)
    var
        Log: Codeunit "XA XRM Log";
    begin
        Log.Add(TriggerName + ' x=' + xRec.Name);
    end;
}

codeunit 81773 "LT XRM Apps Subs"
{
    [EventSubscriber(ObjectType::Table, Database::"XA XRM Multi4", 'OnBeforeInsertEvent', '', false, false)]
    local procedure S4BI(var Rec: Record "XA XRM Multi4"; RunTrigger: Boolean)
    var
        Log: Codeunit "XA XRM Log";
    begin
        if Log.GetSubs() then
            Log.Add('S4.BI r=' + Log.Fmt(Format(Rec."Entry No."), Format(Rec.Serial), Rec.Name) + ' rt=' + Format(RunTrigger) + ' rp=' + Rec.ReadXRec());
    end;

    [EventSubscriber(ObjectType::Table, Database::"XA XRM Multi4", 'OnAfterInsertEvent', '', false, false)]
    local procedure S4AI(var Rec: Record "XA XRM Multi4"; RunTrigger: Boolean)
    var
        Log: Codeunit "XA XRM Log";
    begin
        if Log.GetSubs() then
            Log.Add('S4.AI r=' + Log.Fmt(Format(Rec."Entry No."), Format(Rec.Serial), Rec.Name) + ' rt=' + Format(RunTrigger) + ' rp=' + Rec.ReadXRec());
    end;

    [EventSubscriber(ObjectType::Table, Database::"XA XRM Multi4", 'OnBeforeDeleteEvent', '', false, false)]
    local procedure S4BD(var Rec: Record "XA XRM Multi4"; RunTrigger: Boolean)
    var
        Log: Codeunit "XA XRM Log";
    begin
        if Log.GetSubs() then
            Log.Add('S4.BD r=' + Log.Fmt(Format(Rec."Entry No."), Format(Rec.Serial), Rec.Name) + ' rt=' + Format(RunTrigger) + ' rp=' + Rec.ReadXRec());
    end;

    [EventSubscriber(ObjectType::Table, Database::"XA XRM Multi4", 'OnAfterDeleteEvent', '', false, false)]
    local procedure S4AD(var Rec: Record "XA XRM Multi4"; RunTrigger: Boolean)
    var
        Log: Codeunit "XA XRM Log";
    begin
        if Log.GetSubs() then
            Log.Add('S4.AD r=' + Log.Fmt(Format(Rec."Entry No."), Format(Rec.Serial), Rec.Name) + ' rt=' + Format(RunTrigger) + ' rp=' + Rec.ReadXRec());
    end;

    [EventSubscriber(ObjectType::Table, Database::"Standard Text", 'OnBeforeInsertEvent', '', false, false)]
    local procedure SSBI(var Rec: Record "Standard Text"; RunTrigger: Boolean)
    var
        Log: Codeunit "XA XRM Log";
    begin
        if Log.GetSubs() then
            Log.Add('SS.BI r=' + Log.Fmt(Rec.Code, Rec.Description, '') + ' rt=' + Format(RunTrigger));
    end;

    [EventSubscriber(ObjectType::Table, Database::"Standard Text", 'OnAfterInsertEvent', '', false, false)]
    local procedure SSAI(var Rec: Record "Standard Text"; RunTrigger: Boolean)
    var
        Log: Codeunit "XA XRM Log";
    begin
        if Log.GetSubs() then
            Log.Add('SS.AI r=' + Log.Fmt(Rec.Code, Rec.Description, '') + ' rt=' + Format(RunTrigger));
    end;

    [EventSubscriber(ObjectType::Table, Database::"Standard Text", 'OnBeforeDeleteEvent', '', false, false)]
    local procedure SSBD(var Rec: Record "Standard Text"; RunTrigger: Boolean)
    var
        Log: Codeunit "XA XRM Log";
    begin
        if Log.GetSubs() then
            Log.Add('SS.BD r=' + Log.Fmt(Rec.Code, Rec.Description, '') + ' rt=' + Format(RunTrigger));
    end;

    [EventSubscriber(ObjectType::Table, Database::"Standard Text", 'OnAfterDeleteEvent', '', false, false)]
    local procedure SSAD(var Rec: Record "Standard Text"; RunTrigger: Boolean)
    var
        Log: Codeunit "XA XRM Log";
    begin
        if Log.GetSubs() then
            Log.Add('SS.AD r=' + Log.Fmt(Rec.Code, Rec.Description, '') + ' rt=' + Format(RunTrigger));
    end;

    [EventSubscriber(ObjectType::Table, Database::"Warehouse Class", 'OnBeforeInsertEvent', '', false, false)]
    local procedure SWBI(var Rec: Record "Warehouse Class"; RunTrigger: Boolean)
    var
        Log: Codeunit "XA XRM Log";
    begin
        if Log.GetSubs() then
            Log.Add('SW.BI r=' + Log.Fmt(Rec.Code, Rec.Description, '') + ' rt=' + Format(RunTrigger));
    end;

    [EventSubscriber(ObjectType::Table, Database::"Warehouse Class", 'OnAfterInsertEvent', '', false, false)]
    local procedure SWAI(var Rec: Record "Warehouse Class"; RunTrigger: Boolean)
    var
        Log: Codeunit "XA XRM Log";
    begin
        if Log.GetSubs() then
            Log.Add('SW.AI r=' + Log.Fmt(Rec.Code, Rec.Description, '') + ' rt=' + Format(RunTrigger));
    end;

    [EventSubscriber(ObjectType::Table, Database::"Warehouse Class", 'OnBeforeDeleteEvent', '', false, false)]
    local procedure SWBD(var Rec: Record "Warehouse Class"; RunTrigger: Boolean)
    var
        Log: Codeunit "XA XRM Log";
    begin
        if Log.GetSubs() then
            Log.Add('SW.BD r=' + Log.Fmt(Rec.Code, Rec.Description, '') + ' rt=' + Format(RunTrigger));
    end;

    [EventSubscriber(ObjectType::Table, Database::"Warehouse Class", 'OnAfterDeleteEvent', '', false, false)]
    local procedure SWAD(var Rec: Record "Warehouse Class"; RunTrigger: Boolean)
    var
        Log: Codeunit "XA XRM Log";
    begin
        if Log.GetSubs() then
            Log.Add('SW.AD r=' + Log.Fmt(Rec.Code, Rec.Description, '') + ' rt=' + Format(RunTrigger));
    end;

    [EventSubscriber(ObjectType::Table, Database::"Special Equipment", 'OnBeforeInsertEvent', '', false, false)]
    local procedure SQBI(var Rec: Record "Special Equipment"; RunTrigger: Boolean)
    var
        Log: Codeunit "XA XRM Log";
    begin
        if Log.GetSubs() then
            Log.Add('SQ.BI r=' + Log.Fmt(Rec.Code, Rec.Description, '') + ' rt=' + Format(RunTrigger));
    end;

    [EventSubscriber(ObjectType::Table, Database::"Special Equipment", 'OnAfterInsertEvent', '', false, false)]
    local procedure SQAI(var Rec: Record "Special Equipment"; RunTrigger: Boolean)
    var
        Log: Codeunit "XA XRM Log";
    begin
        if Log.GetSubs() then
            Log.Add('SQ.AI r=' + Log.Fmt(Rec.Code, Rec.Description, '') + ' rt=' + Format(RunTrigger));
    end;

    [EventSubscriber(ObjectType::Table, Database::"Special Equipment", 'OnBeforeDeleteEvent', '', false, false)]
    local procedure SQBD(var Rec: Record "Special Equipment"; RunTrigger: Boolean)
    var
        Log: Codeunit "XA XRM Log";
    begin
        if Log.GetSubs() then
            Log.Add('SQ.BD r=' + Log.Fmt(Rec.Code, Rec.Description, '') + ' rt=' + Format(RunTrigger));
    end;

    [EventSubscriber(ObjectType::Table, Database::"Special Equipment", 'OnAfterDeleteEvent', '', false, false)]
    local procedure SQAD(var Rec: Record "Special Equipment"; RunTrigger: Boolean)
    var
        Log: Codeunit "XA XRM Log";
    begin
        if Log.GetSubs() then
            Log.Add('SQ.AD r=' + Log.Fmt(Rec.Code, Rec.Description, '') + ' rt=' + Format(RunTrigger));
    end;
}
