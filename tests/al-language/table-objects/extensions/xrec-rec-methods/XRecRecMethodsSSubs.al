// Objects of the xRec-after-record-methods probe (al-runner issue 6924); tests in
//   tests/al-language/table-objects/extensions/xrec-rec-methods/XRecRecMethods*Tests.al.
// BC versions: 27, 28, 29

codeunit 78954 "XRT S Subs"
{
    var
        Log: Codeunit "XRT S Log";

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"XRT S Doer", 'OnTouch', '', false, false)]
    local procedure OnTouch(var R: Record "XRT S Tbl")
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

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"XRT S Doer", 'OnTouchVal', '', false, false)]
    local procedure OnTouchVal(R: Record "XRT S Tbl")
    begin
        R.V := 'svl';
        Log.Add('SV r=' + Log.Fmt(R.K, R.V, R.W, R.F, R.GetFilters()));
    end;
}

codeunit 78955 "XRT S Manual"
{
    EventSubscriberInstance = Manual;

    var
        Log: Codeunit "XRT S Log";

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"XRT S Doer", 'OnTouchManual', '', false, false)]
    local procedure OnTouchManual(var R: Record "XRT S Tbl")
    begin
        R.V := 'man';
        Log.Add('MS r=' + Log.Fmt(R.K, R.V, R.W, R.F, R.GetFilters()));
    end;
}
