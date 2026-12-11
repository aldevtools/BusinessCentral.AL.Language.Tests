codeunit 71578 "LT P175 Meta Helper"
{
    procedure OpenOne(var RR: RecordRef; TableNo: Integer; KeyField: Integer; Id: Integer): Boolean
    var
        FR: FieldRef;
    begin
        RR.Open(TableNo);
        FR := RR.Field(KeyField);
        FR.SetRange(Id);
        exit(RR.FindFirst());
    end;

    // Observes the columns FromIdx..ToIdx (positions, not numbers) of the current row as Prefix + column name.
    procedure DumpRange(var Observer: Codeunit "Probe Observer"; var RR: RecordRef; Prefix: Text; FromIdx: Integer; ToIdx: Integer)
    var
        FR: FieldRef;
        i: Integer;
        Shown: Text;
    begin
        for i := FromIdx to ToIdx do begin
            if i <= RR.FieldCount() then begin
                FR := RR.FieldIndex(i);
                if FR.Name = 'App ID' then
                    Shown := 'blank=' + Format(Format(FR.Value) = '{00000000-0000-0000-0000-000000000000}')
                else
                    Shown := Format(FR.Value);
                Observer.Observe(Prefix + FR.Name, Shown);
            end;
        end;
    end;

    procedure ColumnCount(var RR: RecordRef): Integer
    begin
        exit(RR.FieldCount());
    end;

    procedure NamedValue(var RR: RecordRef; ColumnName: Text): Text
    var
        FR: FieldRef;
        i: Integer;
    begin
        for i := 1 to RR.FieldCount() do begin
            FR := RR.FieldIndex(i);
            if FR.Name = ColumnName then
                exit(Format(FR.Value));
        end;
        exit('nofield');
    end;

    procedure ColumnNames(var RR: RecordRef): Text
    var
        FR: FieldRef;
        i: Integer;
        Result: Text;
    begin
        for i := 1 to RR.FieldCount() do begin
            FR := RR.FieldIndex(i);
            Result += FR.Name + ',';
        end;
        exit(Result);
    end;

    // One line per row of Report Layout List for the report: the stable columns only.
    procedure LayoutRows(var Observer: Codeunit "Probe Observer"; Prefix: Text; ReportId: Integer)
    var
        RR: RecordRef;
        FR: FieldRef;
        Info: ModuleInfo;
        Rows: Integer;
        AppIdFieldValue: Text;
        i: Integer;
    begin
        NavApp.GetCurrentModuleInfo(Info);
        RR.Open(2000000234);
        FR := RR.Field(1);
        for i := 1 to RR.FieldCount() do begin
            FR := RR.FieldIndex(i);
            if FR.Name = 'Report ID' then
                FR.SetRange(ReportId);
        end;
        Observer.Observe(Prefix + 'columns', ColumnNames(RR));
        if RR.FindSet() then
            repeat
                Rows += 1;
                Observer.Observe(Prefix + 'row' + Format(Rows),
                    'name=' + NamedValue(RR, 'Name') + ';caption=' + NamedValue(RR, 'Caption') + ';format=' + NamedValue(RR, 'Layout Format') +
                    ';desc=' + NamedValue(RR, 'Description') + ';obsolete=' + NamedValue(RR, 'IsObsolete'));
                AppIdFieldValue := NamedValue(RR, 'Application ID');
                Observer.Observe(Prefix + 'row' + Format(Rows) + ' app is this app', Format(AppIdFieldValue = Format(Info.Id())));
            until RR.Next() = 0;
        Observer.Observe(Prefix + 'rows', Format(Rows));
    end;
}
