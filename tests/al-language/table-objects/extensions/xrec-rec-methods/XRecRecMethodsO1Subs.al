// Objects of the xRec-after-record-methods probe (al-runner issue 6924); tests in
//   tests/al-language/table-objects/extensions/xrec-rec-methods/XRecRecMethods*Tests.al.
// BC versions: 27, 28, 29

codeunit 78973 "XRT O1 Subs"
{
    var
        Log: Codeunit "XRT O1 Log";

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"XRT O1 Doer", 'OnTouch', '', false, false)]
    local procedure OnTouch(var R: Record "XRT O1 Tbl")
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

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"XRT O1 Doer", 'OnTouchVal', '', false, false)]
    local procedure OnTouchVal(R: Record "XRT O1 Tbl")
    begin
        R.V := 'svl';
        Log.Add('SV r=' + Log.Fmt(R.K, R.V, R.W, R.F, R.GetFilters()));
    end;
}

codeunit 78974 "XRT O1 Manual"
{
    EventSubscriberInstance = Manual;

    var
        Log: Codeunit "XRT O1 Log";

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"XRT O1 Doer", 'OnTouchManual', '', false, false)]
    local procedure OnTouchManual(var R: Record "XRT O1 Tbl")
    begin
        R.V := 'man';
        Log.Add('MS r=' + Log.Fmt(R.K, R.V, R.W, R.F, R.GetFilters()));
    end;
}
