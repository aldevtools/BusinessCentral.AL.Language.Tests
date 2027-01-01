// Fixtures of codeunit 69153 "RRS RecRef State Tests". Every report logs the view its data item holds
// in OnPreDataItem, then the Ids it reads.

table 69152 "RRS Row"
{
    fields
    {
        field(1; Id; Integer) { }
        field(2; Grp; Code[10]) { }
        field(3; Num; Integer) { }
    }
    keys
    {
        key(PK; Id) { }
        key(K2; Grp, Id) { }
    }
}

codeunit 69152 "RRS Log"
{
    SingleInstance = true;

    var
        Rows: Text;

    procedure Add(Value: Text)
    begin
        Rows += Value;
    end;

    procedure Take() Result: Text
    begin
        Result := Rows;
        Rows := '';
    end;
}

report 69152 "RRS Plain"
{
    DefaultLayout = RDLC;
    RDLCLayout = './datatypes/report/saveas/recref-params/RrpLayout.rdlc';

    dataset
    {
        dataitem(Row; "RRS Row")
        {
            column(LineCode; Id) { }

            trigger OnPreDataItem()
            begin
                Log.Add('{' + Row.GetView(false) + '}');
            end;

            trigger OnAfterGetRecord()
            begin
                Log.Add(Format(Row.Id));
            end;
        }
    }

    var
        Log: Codeunit "RRS Log";
}

report 69153 "RRS Sorted"
{
    DefaultLayout = RDLC;
    RDLCLayout = './datatypes/report/saveas/recref-params/RrpLayout.rdlc';

    dataset
    {
        dataitem(Row; "RRS Row")
        {
            DataItemTableView = sorting(Grp, Id);
            column(LineCode; Id) { }

            trigger OnPreDataItem()
            begin
                Log.Add('{' + Row.GetView(false) + '}');
            end;

            trigger OnAfterGetRecord()
            begin
                Log.Add(Format(Row.Id));
            end;
        }
    }

    var
        Log: Codeunit "RRS Log";
}

report 69154 "RRS Where"
{
    DefaultLayout = RDLC;
    RDLCLayout = './datatypes/report/saveas/recref-params/RrpLayout.rdlc';

    dataset
    {
        dataitem(Row; "RRS Row")
        {
            DataItemTableView = sorting(Grp, Id) where(Grp = const('X'));
            column(LineCode; Id) { }

            trigger OnPreDataItem()
            begin
                Log.Add('{' + Row.GetView(false) + '}');
            end;

            trigger OnAfterGetRecord()
            begin
                Log.Add(Format(Row.Id));
            end;
        }
    }

    var
        Log: Codeunit "RRS Log";
}
