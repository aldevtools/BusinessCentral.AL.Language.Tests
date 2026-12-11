// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-table-ext-object
// Scope: in-scope
// Table extensions of the xRec probe on three and four table extensions from different apps (main app test
// XRecMsMultiAppsTests.al, al-runner issues 6924, 9180, 9206): every insert and delete trigger logs Rec, xRec, a local
// procedure's xRec (lp) and, for XApp A's tables, Rec.ReadXRec() (rp) into "XA XRM Log" of XApp A. Base Application tables
// extended: Standard Text (by B, C, D and the main app), Warehouse Class (by B and the main app), Special Equipment (by B, D
// and the main app).

tableextension 81795 "XD XRM Multi3 Ext" extends "XA XRM Multi3"
{
    trigger OnBeforeInsert()
    begin
        LogTrigger('D.3.BI');
    end;

    trigger OnInsert()
    begin
        LogTrigger('D.3.I');
    end;

    trigger OnAfterInsert()
    begin
        LogTrigger('D.3.AI');
    end;

    trigger OnBeforeDelete()
    begin
        LogTrigger('D.3.BD');
    end;

    trigger OnDelete()
    begin
        LogTrigger('D.3.D');
    end;

    trigger OnAfterDelete()
    begin
        LogTrigger('D.3.AD');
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

tableextension 81796 "XD XRM Multi4 Ext" extends "XA XRM Multi4"
{
    trigger OnBeforeInsert()
    begin
        LogTrigger('D.4.BI');
    end;

    trigger OnInsert()
    begin
        LogTrigger('D.4.I');
    end;

    trigger OnAfterInsert()
    begin
        LogTrigger('D.4.AI');
    end;

    trigger OnBeforeDelete()
    begin
        LogTrigger('D.4.BD');
    end;

    trigger OnDelete()
    begin
        LogTrigger('D.4.D');
    end;

    trigger OnAfterDelete()
    begin
        LogTrigger('D.4.AD');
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

tableextension 81797 "XD XRM StdText Ext" extends "Standard Text"
{
    trigger OnBeforeInsert()
    begin
        LogTrigger('D.S.BI');
    end;

    trigger OnInsert()
    begin
        LogTrigger('D.S.I');
    end;

    trigger OnAfterInsert()
    begin
        LogTrigger('D.S.AI');
    end;

    trigger OnBeforeDelete()
    begin
        LogTrigger('D.S.BD');
    end;

    trigger OnDelete()
    begin
        LogTrigger('D.S.D');
    end;

    trigger OnAfterDelete()
    begin
        LogTrigger('D.S.AD');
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

tableextension 81798 "XD XRM SpecEquip Ext" extends "Special Equipment"
{
    trigger OnBeforeInsert()
    begin
        LogTrigger('D.Q.BI');
    end;

    trigger OnInsert()
    begin
        LogTrigger('D.Q.I');
    end;

    trigger OnAfterInsert()
    begin
        LogTrigger('D.Q.AI');
    end;

    trigger OnBeforeDelete()
    begin
        LogTrigger('D.Q.BD');
    end;

    trigger OnDelete()
    begin
        LogTrigger('D.Q.D');
    end;

    trigger OnAfterDelete()
    begin
        LogTrigger('D.Q.AD');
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


tableextension 81806 "XD XRM Order Ext" extends "XA XRM Order"
{
    trigger OnBeforeInsert()
    begin
        LogTrigger('D.BI');
    end;

    trigger OnInsert()
    begin
        LogTrigger('D.I');
    end;

    trigger OnAfterInsert()
    begin
        LogTrigger('D.AI');
    end;

    trigger OnBeforeDelete()
    begin
        LogTrigger('D.BD');
    end;

    trigger OnDelete()
    begin
        LogTrigger('D.D');
    end;

    trigger OnAfterDelete()
    begin
        LogTrigger('D.AD');
    end;

    local procedure LogTrigger(TriggerName: Text)
    var
        Log: Codeunit "XA XRM Log";
    begin
        Log.Add(TriggerName + ' x=' + xRec.Name);
    end;
}
