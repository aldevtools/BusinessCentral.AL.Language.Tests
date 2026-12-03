// Objects of the xRec-after-record-methods probe (al-runner issue 6924); tests in
//   tests/al-language/table-objects/extensions/xrec-rec-methods/XRecRecMethods*Tests.al.
// BC versions: 27, 28, 29

codeunit 78961 "XRT N Subs"
{
    var
        Log: Codeunit "XRT N Log";

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"XRT N Doer", 'OnTouch', '', false, false)]
    local procedure OnTouch(var R: Record "XRT N Tbl")
    begin
        case Log.CurAct() of
            20:
                Log.Add('S r=' + Log.Fmt(R.K, R.V, R.W, R.F, R.GetFilters()));
            21, 25:
                begin
                    R.V := 'sub';
                    Log.Add('S r=' + Log.Fmt(R.K, R.V, R.W, R.F, R.GetFilters()));
                end;
        end;
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"XRT N Doer", 'OnTouchVal', '', false, false)]
    local procedure OnTouchVal(R: Record "XRT N Tbl")
    begin
        R.V := 'svl';
        Log.Add('SV r=' + Log.Fmt(R.K, R.V, R.W, R.F, R.GetFilters()));
    end;
}

codeunit 78962 "XRT N Manual"
{
    EventSubscriberInstance = Manual;

    var
        Log: Codeunit "XRT N Log";

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"XRT N Doer", 'OnTouchManual', '', false, false)]
    local procedure OnTouchManual(var R: Record "XRT N Tbl")
    begin
        R.V := 'man';
        Log.Add('MS r=' + Log.Fmt(R.K, R.V, R.W, R.F, R.GetFilters()));
    end;
}

table 78964 "XRT N Host"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; K; Code[20]) { }
        field(2; Go; Integer)
        {
            trigger OnValidate()
            var
                Nest: Codeunit "XRT N Nest";
            begin
                Nest.DoOp(Go);
            end;
        }
    }

    keys
    {
        key(PK; K) { Clustered = true; }
    }
}

codeunit 78965 "XRT N Nest"
{
    procedure DoOp(Op: Integer)
    var
        R: Record "XRT N Tbl";
    begin
        R.Get('OLD');
        case Op of
            1:
                begin
                    R.Init();
                    R.K := 'NEW';
                    R.V := 'buf';
                    R.W := 'buf';
                    R.Insert(true);
                end;
            2:
                begin
                    R.V := 'buf';
                    R.Delete(true);
                end;
        end;
    end;
}
