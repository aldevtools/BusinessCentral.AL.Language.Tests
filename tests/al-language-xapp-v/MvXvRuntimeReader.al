// Reads the object and field lists from fixture V, which sees only the stubs' apps (MvMovedRuntimeLists.al).
namespace ALLanguage.MovedRunUser;

using System.Reflection;

codeunit 56902 "LT MVR XV Reader"
{
    TableNo = "LT MVR XB Exchange";

    trigger OnRun()
    var
        AppId: Guid;
    begin
        case Rec.Cell of
            'Ref':
                Rec.Result := CopyStr(RefCells(Rec.Id), 1, MaxStrLen(Rec.Result));
            'Counts':
                begin
                    Evaluate(AppId, Rec.Result);
                    Rec.Result := CopyStr(Counts(AppId), 1, MaxStrLen(Rec.Result));
                end;
            else
                Rec.Result := CopyStr(Rows(Rec.Cell, Rec.Id), 1, MaxStrLen(Rec.Result));
        end;
    end;

    procedure Rows(ListName: Text; TableId: Integer): Text
    begin
        case ListName of
            'AllObj':
                exit(AllObjRows(TableId));
            'WithCaption':
                exit(CaptionRows(TableId));
            'TableMeta':
                exit(TableMetaRows(TableId));
            'Field':
                exit(FieldRows(TableId));
            'Key':
                exit(KeyRows(TableId));
#if BC28PLUS
            'KeyApp':
                exit(KeyAppRows(TableId));
#endif
            'Relations':
                exit(RelationRows(TableId));
        end;
        Error('Unknown list %1', ListName);
    end;

    local procedure AllObjRows(TableId: Integer): Text
    var
        AllObj: Record AllObj;
        Result: Text;
    begin
        AllObj.SetFilter("Object Type", '%1|%2', AllObj."Object Type"::TableData, AllObj."Object Type"::Table);
        AllObj.SetRange("Object ID", TableId);
        if AllObj.FindSet() then
            repeat
                Result += StrSubstNo('[%1|%2|%3]', AllObj."Object Type", AllObj."Object Name", AppOf(AllObj."App Package ID"));
            until AllObj.Next() = 0;
        exit(Result);
    end;

    local procedure CaptionRows(TableId: Integer): Text
    var
        AllObj: Record AllObjWithCaption;
        Result: Text;
    begin
        AllObj.SetFilter("Object Type", '%1|%2', AllObj."Object Type"::TableData, AllObj."Object Type"::Table);
        AllObj.SetRange("Object ID", TableId);
        if AllObj.FindSet() then
            repeat
                Result += StrSubstNo('[%1|%2|%3|%4|%5|%6]', AllObj."Object Type", AllObj."Object Name", AllObj."Object Caption",
                    AllObj."Object Subtype", AppOf(AllObj."App Package ID"), AppOf(AllObj."App ID"));
            until AllObj.Next() = 0;
        exit(Result);
    end;

    local procedure TableMetaRows(TableId: Integer): Text
    var
        TableMeta: Record "Table Metadata";
        Result: Text;
    begin
        TableMeta.SetRange(ID, TableId);
        if TableMeta.FindSet() then
            repeat
                Result += StrSubstNo('[%1|%2|%3|%4]', TableMeta.Name, TableMeta.Caption, TableMeta.ObsoleteState, AppOf(TableMeta."App ID"));
            until TableMeta.Next() = 0;
        exit(Result);
    end;

    local procedure FieldRows(TableId: Integer): Text
    var
        FieldRec: Record Field;
        Result: Text;
    begin
        // The system fields (2000000000 and up) are left out.
        FieldRec.SetRange(TableNo, TableId);
        FieldRec.SetRange("No.", 1, 1999999999);
        if FieldRec.FindSet() then
            repeat
                Result += StrSubstNo('[%1|%2|%3|%4|%5|%6]', FieldRec."No.", FieldRec.FieldName, FieldRec."Type Name", FieldRec."Field Caption",
                    FieldRec.ObsoleteState, AppOf(FieldRec."App Package ID"));
            until FieldRec.Next() = 0;
        exit(Result);
    end;

    local procedure KeyRows(TableId: Integer): Text
    var
        KeyRec: Record "Key";
        Result: Text;
    begin
        KeyRec.SetRange(TableNo, TableId);
        if KeyRec.FindSet() then
            repeat
                Result += StrSubstNo('[%1|%2|%3]', KeyRec."No.", KeyRec."Key", KeyRec.ObsoleteState);
            until KeyRec.Next() = 0;
        exit(Result);
    end;

#if BC28PLUS
    // The "Source App ID" column of the Key table is new in BC 28.
    local procedure KeyAppRows(TableId: Integer): Text
    var
        KeyRec: Record "Key";
        Result: Text;
    begin
        KeyRec.SetRange(TableNo, TableId);
        if KeyRec.FindSet() then
            repeat
                Result += StrSubstNo('[%1|%2]', KeyRec."No.", AppOf(KeyRec."Source App ID"));
            until KeyRec.Next() = 0;
        exit(Result);
    end;
#endif

    local procedure RelationRows(TableId: Integer): Text
    var
        Relation: Record "Table Relations Metadata";
        Result: Text;
    begin
        Relation.SetRange("Table ID", TableId);
        if Relation.FindSet() then
            repeat
                Result += StrSubstNo('[%1|%2|%3]', Relation."Field No.", Relation."Related Table ID", Relation."Related Field No.");
            until Relation.Next() = 0;
        exit(Result);
    end;

    local procedure AppOf(Id: Guid): Text
    var
        Info: ModuleInfo;
        Names: List of [Text];
        Apps: List of [Text];
        i: Integer;
    begin
        // An App ID or a package id, as a short app name.
        AddApp(Apps, Names, 'cd6a4292-f27b-4af9-89bc-15a5956f5c71', 'XApp A');
        AddApp(Apps, Names, 'c87ced6d-11a6-4ad2-87c7-ac10083d0a2f', 'XApp B');
        AddApp(Apps, Names, '01a5e2c7-4f3b-4d1e-9b6a-2c8d7e1f0a53', 'XApp N');
        AddApp(Apps, Names, '5b0e7c3d-91a4-4f6e-b2d8-3c7a1e9f4d26', 'XApp V');
        AddApp(Apps, Names, 'f3552374-a1f2-4356-848e-196002525837', 'Business Foundation');
        AddApp(Apps, Names, '437dbf0e-84ff-417a-965d-ed2bb9650972', 'Base Application');
        for i := 1 to Apps.Count() do
            if NavApp.GetModuleInfo(Apps.Get(i), Info) then
                if (Id = Info.Id()) or (Id = Info.PackageId()) then
                    exit(Names.Get(i));
        exit('other');
    end;

    local procedure AddApp(var Apps: List of [Text]; var Names: List of [Text]; Id: Text; Name: Text)
    begin
        Apps.Add(Id);
        Names.Add(Name);
    end;

    procedure RefCells(TableNo: Integer): Text
    var
        Ref: RecordRef;
        F: FieldRef;
        Result: Text;
        i: Integer;
    begin
        Ref.Open(TableNo);
        Ref.DeleteAll();
        Result := StrSubstNo('no=%1 name=%2 caption=%3 fields=%4 :', Ref.Number(), Ref.Name(), Ref.Caption(), Ref.FieldCount());
        for i := 1 to Ref.FieldCount() do begin
            F := Ref.FieldIndex(i);
            Result += StrSubstNo('%1/%2/%3/%4/%5,', F.Number(), F.Name(), F.Caption(), F.Type(), F.Length());
        end;
        Ref.Init();
        F := Ref.Field(1);
        F.Value := 900;
        Result += ' insert=' + Format(Ref.Insert(true));
        Result += ' after=' + Format(Ref.Count());
        Clear(Ref);
        Ref.Open(TableNo);
        Ref.Field(1).SetRange(900);
        Result += ' found=' + Format(Ref.FindFirst()) + ' row=';
        for i := 1 to Ref.FieldCount() do
            Result += Format(Ref.FieldIndex(i).Value()) + '/';
        Ref.DeleteAll();
        exit(Result);
    end;

    procedure Counts(AppId: Guid): Text
    var
        Info: ModuleInfo;
        AllObj: Record AllObj;
        AllObjCap: Record AllObjWithCaption;
        Result: Text;
    begin
        // The table rows of this app's package among the ids of these probe tables.
        NavApp.GetModuleInfo(AppId, Info);
        AllObj.SetRange("App Package ID", Info.PackageId());
        AllObj.SetFilter("Object Type", '%1|%2', AllObj."Object Type"::TableData, AllObj."Object Type"::Table);
        AllObj.SetFilter("Object ID", '56933|56934|56935|56936|56937|56938|56939');
        AllObjCap.SetRange("App Package ID", Info.PackageId());
        AllObjCap.SetFilter("Object Type", '%1|%2', AllObjCap."Object Type"::TableData, AllObjCap."Object Type"::Table);
        AllObjCap.SetFilter("Object ID", '56933|56934|56935|56936|56937|56938|56939');
        Result := StrSubstNo('AllObj %1:', AllObj.Count());
        if AllObj.FindSet() then
            repeat
                Result += Format(AllObj."Object ID", 0, 9) + ',';
            until AllObj.Next() = 0;
        exit(Result + StrSubstNo(' WithCaption %1', AllObjCap.Count()));
    end;
}
