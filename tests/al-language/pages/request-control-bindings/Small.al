report 62270 "LT RqM Small"
{
    ProcessingOnly = true;

    requestpage
    {
        layout
        {
            area(Content)
            {
                field(ng; sNg) { ApplicationArea = All; trigger OnValidate() begin L.Add('val ng ' + Format(sNg)); end; }
                field(bare; sBare) { ApplicationArea = All; }
                field(bareR; R."In") { ApplicationArea = All; }
                field(bareA; aIn[2]) { ApplicationArea = All; }
                group(G)
                {
                    field(nt; sNt) { ApplicationArea = All; }
                    field(tv; R.Vi) { ApplicationArea = All; trigger OnValidate() begin L.Add('control ' + Format(R.Vi) + ' ' + Format(R."In")); end; }
                    field(tv2; R2.Vi) { ApplicationArea = All; }
                    field(tmp; T.En) { ApplicationArea = All; trigger OnValidate() begin L.Add('val tmp ' + Format(T.En.AsInteger())); end; }
                    field(e2; R.Ve) { ApplicationArea = All; trigger OnValidate() begin L.Add('val e2 ' + Format(R.Ve.AsInteger())); end; }
                    field(e4; sVe) { ApplicationArea = All; trigger OnValidate() begin L.Add('val e4 ' + Format(sVe.AsInteger())); end; }
                }
            }
        }

        var
            sNg: Integer;
            sBare: Integer;
            sNt: Integer;
            sVe: Enum "LT RqM Cap";
    }

    var
        R: Record "LT RqM Setup";
        R2: Record "LT RqM Setup";
        T: Record "LT RqM Setup" temporary;
        L: Codeunit "LT RqM Log";
        aIn: array[2] of Integer;

    trigger OnPreReport()
    begin
        L.Add(StrSubstNo('report %1 %2 %3 %4 %5 %6 %7', R."In", aIn[2], R.Vi, R2.Vi, R2."In", T.En.AsInteger(), R.Ve.AsInteger()));
    end;
}

report 62271 "LT RqM Saved"
{
    ProcessingOnly = true;

    requestpage
    {
        SaveValues = true;

        layout
        {
            area(Content)
            {
                group(G)
                {
                    field(gv; vIn) { ApplicationArea = All; }
                    field(f; R."In") { ApplicationArea = All; }
                    field(a; aIn[2]) { ApplicationArea = All; }
                    field(s; sIn) { ApplicationArea = All; }
                    field(se; sEn) { ApplicationArea = All; }
                }
            }
        }

        var
            sIn: Integer;
            sEn: Enum "LT RqM Enum";
    }

    var
        R: Record "LT RqM Setup";
        L: Codeunit "LT RqM Log";
        vIn: Integer;
        aIn: array[2] of Integer;
}
