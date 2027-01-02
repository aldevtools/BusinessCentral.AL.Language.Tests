report 62268 "LT RqM Section"
{
    ProcessingOnly = true;

    requestpage
    {
        layout
        {
            area(Content)
            {
                group(G)
                {
                    field(c01; sTx) { ApplicationArea = All; trigger OnValidate() begin L.Add('val ' + Format(sTx, 0, 9)); end; }
                    field(c02; sCd) { ApplicationArea = All; trigger OnValidate() begin L.Add('val ' + Format(sCd, 0, 9)); end; }
                    field(c03; sIn) { ApplicationArea = All; trigger OnValidate() begin L.Add('val ' + Format(sIn, 0, 9)); end; }
                    field(c04; sBi) { ApplicationArea = All; trigger OnValidate() begin L.Add('val ' + Format(sBi, 0, 9)); end; }
                    field(c05; sDe) { ApplicationArea = All; trigger OnValidate() begin L.Add('val ' + Format(sDe, 0, 9)); end; }
                    field(c06; sBo) { ApplicationArea = All; trigger OnValidate() begin L.Add('val ' + Format(sBo, 0, 9)); end; }
                    field(c07; sDa) { ApplicationArea = All; trigger OnValidate() begin L.Add('val ' + Format(sDa, 0, 9)); end; }
                    field(c08; sTi) { ApplicationArea = All; trigger OnValidate() begin L.Add('val ' + Format(sTi, 0, 9)); end; }
                    field(c09; sDt) { ApplicationArea = All; trigger OnValidate() begin L.Add('val ' + Format(sDt, 0, 9)); end; }
                    field(c10; sDu) { ApplicationArea = All; trigger OnValidate() begin L.Add('val ' + Format(sDu, 0, 9)); end; }
                    field(c11; sGu) { ApplicationArea = All; trigger OnValidate() begin L.Add('val ' + Format(sGu, 0, 9)); end; }
                    field(c12; sDf) { ApplicationArea = All; trigger OnValidate() begin L.Add('val ' + Format(sDf, 0, 9)); end; }
                    field(c13; sOp) { ApplicationArea = All; trigger OnValidate() begin L.Add('val ' + Format(sOp, 0, 9)); end; }
                    field(c14; sEn) { ApplicationArea = All; trigger OnValidate() begin L.Add('val ' + Format(sEn, 0, 9)); end; }
                }
            }
        }

        trigger OnOpenPage()
        begin
            sTx := 'Pre';
            sCd := 'PRE';
            sIn := 7;
            sBi := 7;
            sDe := 7.5;
            sBo := true;
            sDa := 20260102D;
            sTi := 020000T;
            sDt := CreateDateTime(20260102D, 020000T);
            sDu := 3600000;
            sGu := '{11111111-2222-3333-4444-555555555555}';
            Evaluate(sDf, '<1W>');
            sOp := sOp::Gamma;
            sEn := sEn::Gamma;
        end;

        trigger OnQueryClosePage(CloseAction: Action): Boolean
        begin
            case L.Which() of
                1: L.Add('close ' + Format(sTx, 0, 9));
                2: L.Add('close ' + Format(sCd, 0, 9));
                3: L.Add('close ' + Format(sIn, 0, 9));
                4: L.Add('close ' + Format(sBi, 0, 9));
                5: L.Add('close ' + Format(sDe, 0, 9));
                6: L.Add('close ' + Format(sBo, 0, 9));
                7: L.Add('close ' + Format(sDa, 0, 9));
                8: L.Add('close ' + Format(sTi, 0, 9));
                9: L.Add('close ' + Format(sDt, 0, 9));
                10: L.Add('close ' + Format(sDu, 0, 9));
                11: L.Add('close ' + Format(sGu, 0, 9));
                12: L.Add('close ' + Format(sDf, 0, 9));
                13: L.Add('close ' + Format(sOp, 0, 9));
                14: L.Add('close ' + Format(sEn, 0, 9));
            end;
        end;

        var
            sTx: Text;
            sCd: Code[20];
            sIn: Integer;
            sBi: BigInteger;
            sDe: Decimal;
            sBo: Boolean;
            sDa: Date;
            sTi: Time;
            sDt: DateTime;
            sDu: Duration;
            sGu: Guid;
            sDf: DateFormula;
            sOp: Option Alpha,Beta,Gamma;
            sEn: Enum "LT RqM Enum";
    }

    var
        L: Codeunit "LT RqM Log";
}
