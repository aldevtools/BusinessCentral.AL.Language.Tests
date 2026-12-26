// Cross-app fixture V sees fixture B's Moved stub of table 56934 and not fixture A's live table. Each cell uses a Record bound to
// the stub by its namespace-qualified name. The test app runs the cells by number (MvMovedRuntimeCells.al).
// local object: the Moved state of a table's declarations is under test.
namespace ALLanguage.MovedRunUser;

codeunit 56900 "LT MVR XV Cells"
{
    TableNo = "LT MVR XB Exchange";

    trigger OnRun()
    begin
        case Rec.Cell of
            'InsertPlain':
                Rec.Result := InsertPlain();
            'InsertTrigger':
                Rec.Result := InsertTrigger();
            'InitNum':
                Rec.Result := InitNum();
            'GetRow':
                Rec.Result := GetRow();
            'CountRows':
                Rec.Result := CountRows();
            'NameOf':
                Rec.Result := NameOf();
            'CaptionOf':
                Rec.Result := CaptionOf();
            'FieldCaptionOf':
                Rec.Result := FieldCaptionOf();
            'ValidateChecked':
                Rec.Result := ValidateChecked();
            'ModifyRow':
                Rec.Result := ModifyRow();
            'DeleteRow':
                Rec.Result := DeleteRow();
            'FindRows':
                Rec.Result := FindRows();
            'GetTableOf':
                Rec.Result := GetTableOf();
            'SetTableOf':
                Rec.Result := SetTableOf();
            'RecordIdOf':
                Rec.Result := RecordIdOf();
            'AssignRow':
                Rec.Result := AssignRow();
            'TempInsert':
                Rec.Result := TempInsert();
            else
                Error('Unknown cell %1', Rec.Cell);
        end;
    end;

    local procedure InsertPlain(): Text
    var
        Row: Record ALLanguage.MovedRun."LT MVR XA Ns Row";
    begin
        Row.Init();
        Row.Id := 1;
        Row.Name := 'plain';
        Row.Insert();
        exit(Format(Row.Count()));
    end;

    local procedure InsertTrigger(): Text
    var
        Row: Record ALLanguage.MovedRun."LT MVR XA Ns Row";
    begin
        Row.Init();
        Row.Id := 2;
        Row.Name := 'trigger';
        exit(Format(Row.Insert(true)) + ' ' + Row.Stamp);
    end;

    local procedure InitNum(): Text
    var
        Row: Record ALLanguage.MovedRun."LT MVR XA Ns Row";
    begin
        Row.Init();
        exit(Format(Row.Num));
    end;

    local procedure GetRow(): Text
    var
        Row: Record ALLanguage.MovedRun."LT MVR XA Ns Row";
    begin
        exit(Format(Row.Get(10)) + ' ' + Row.Name);
    end;

    local procedure CountRows(): Text
    var
        Row: Record ALLanguage.MovedRun."LT MVR XA Ns Row";
    begin
        exit(Format(Row.Count()));
    end;

    local procedure NameOf(): Text
    var
        Row: Record ALLanguage.MovedRun."LT MVR XA Ns Row";
    begin
        exit(Row.TableName());
    end;

    local procedure CaptionOf(): Text
    var
        Row: Record ALLanguage.MovedRun."LT MVR XA Ns Row";
    begin
        exit(Row.TableCaption());
    end;

    local procedure FieldCaptionOf(): Text
    var
        Row: Record ALLanguage.MovedRun."LT MVR XA Ns Row";
    begin
        exit(Row.FieldCaption(Name) + ' ' + Row.FieldName(Name) + ' ' + Format(Row.FieldNo(Name)));
    end;

    local procedure ValidateChecked(): Text
    var
        Row: Record ALLanguage.MovedRun."LT MVR XA Ns Row";
    begin
        Row.Init();
        Row.Id := 3;
        Row.Validate(Checked, 5);
        exit(Row.Stamp);
    end;

    local procedure ModifyRow(): Text
    var
        Row: Record ALLanguage.MovedRun."LT MVR XA Ns Row";
    begin
        Row.Get(10);
        Row.Name := 'changed';
        exit(Format(Row.Modify()));
    end;

    local procedure DeleteRow(): Text
    var
        Row: Record ALLanguage.MovedRun."LT MVR XA Ns Row";
    begin
        Row.Get(10);
        exit(Format(Row.Delete()) + ' ' + Format(Row.IsEmpty()));
    end;

    local procedure FindRows(): Text
    var
        Row: Record ALLanguage.MovedRun."LT MVR XA Ns Row";
        Result: Text;
    begin
        Row.SetRange(Name, 'seed');
        if Row.FindSet() then
            repeat
                Result += Format(Row.Id) + ',';
            until Row.Next() = 0;
        exit(Result);
    end;

    local procedure GetTableOf(): Text
    var
        Row: Record ALLanguage.MovedRun."LT MVR XA Ns Row";
        Ref: RecordRef;
    begin
        Row.Get(10);
        Ref.GetTable(Row);
        exit(StrSubstNo('%1 %2 %3 %4 %5', Ref.Number(), Ref.Name(), Ref.Caption(), Ref.FieldCount(), Ref.Field(2).Value()));
    end;

    local procedure SetTableOf(): Text
    var
        Row: Record ALLanguage.MovedRun."LT MVR XA Ns Row";
        Ref: RecordRef;
    begin
        Ref.Open(56934);
        Ref.Field(1).Value := 10;
        Ref.Find();
        Ref.SetTable(Row);
        exit(Row.Name);
    end;

    local procedure RecordIdOf(): Text
    var
        Row: Record ALLanguage.MovedRun."LT MVR XA Ns Row";
    begin
        Row.Get(10);
        exit(Format(Row.RecordId(), 0, 1));
    end;

    local procedure AssignRow(): Text
    var
        Row: Record ALLanguage.MovedRun."LT MVR XA Ns Row";
        Other: Record ALLanguage.MovedRun."LT MVR XA Ns Row";
    begin
        Row.Get(10);
        Other := Row;
        exit(Other.Name);
    end;

    local procedure TempInsert(): Text
    var
        Row: Record ALLanguage.MovedRun."LT MVR XA Ns Row";
        TempRow: Record ALLanguage.MovedRun."LT MVR XA Ns Row" temporary;
    begin
        TempRow.Init();
        TempRow.Id := 4;
        exit(Format(TempRow.Insert(true)) + ' ' + TempRow.Stamp + ' ' + Format(Row.Count()));
    end;
}
