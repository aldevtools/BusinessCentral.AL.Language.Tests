codeunit 78976 "XRT O2 Subs"
{
    var
        Log: Codeunit "XRT O2 Log";

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"XRT O2 Doer", 'OnTouch', '', false, false)]
    local procedure OnTouch(var R: Record "XRT O2 Tbl")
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

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"XRT O2 Doer", 'OnTouchVal', '', false, false)]
    local procedure OnTouchVal(R: Record "XRT O2 Tbl")
    begin
        R.V := 'svl';
        Log.Add('SV r=' + Log.Fmt(R.K, R.V, R.W, R.F, R.GetFilters()));
    end;
}

codeunit 78977 "XRT O2 Manual"
{
    EventSubscriberInstance = Manual;

    var
        Log: Codeunit "XRT O2 Log";

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"XRT O2 Doer", 'OnTouchManual', '', false, false)]
    local procedure OnTouchManual(var R: Record "XRT O2 Tbl")
    begin
        R.V := 'man';
        Log.Add('MS r=' + Log.Fmt(R.K, R.V, R.W, R.F, R.GetFilters()));
    end;
}
