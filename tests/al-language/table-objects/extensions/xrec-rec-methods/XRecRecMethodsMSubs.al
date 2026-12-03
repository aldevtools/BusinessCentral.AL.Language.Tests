codeunit 78970 "XRT M Subs"
{
    var
        Log: Codeunit "XRT M Log";

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"XRT M Doer", 'OnTouch', '', false, false)]
    local procedure OnTouch(var R: Record "XRT M Tbl")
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

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"XRT M Doer", 'OnTouchVal', '', false, false)]
    local procedure OnTouchVal(R: Record "XRT M Tbl")
    begin
        R.V := 'svl';
        Log.Add('SV r=' + Log.Fmt(R.K, R.V, R.W, R.F, R.GetFilters()));
    end;
}

codeunit 78971 "XRT M Manual"
{
    EventSubscriberInstance = Manual;

    var
        Log: Codeunit "XRT M Log";

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"XRT M Doer", 'OnTouchManual', '', false, false)]
    local procedure OnTouchManual(var R: Record "XRT M Tbl")
    begin
        R.V := 'man';
        Log.Add('MS r=' + Log.Fmt(R.K, R.V, R.W, R.F, R.GetFilters()));
    end;
}
