report 62265 "LT RqM Global"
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
                    field(c01; vTx) { ApplicationArea = All; trigger OnValidate() begin L.Add('val ' + Format(vTx, 0, 9)); end; }
                    field(c02; vCd) { ApplicationArea = All; trigger OnValidate() begin L.Add('val ' + Format(vCd, 0, 9)); end; }
                    field(c03; vIn) { ApplicationArea = All; trigger OnValidate() begin L.Add('val ' + Format(vIn, 0, 9)); end; }
                    field(c04; vBi) { ApplicationArea = All; trigger OnValidate() begin L.Add('val ' + Format(vBi, 0, 9)); end; }
                    field(c05; vDe) { ApplicationArea = All; trigger OnValidate() begin L.Add('val ' + Format(vDe, 0, 9)); end; }
                    field(c06; vBo) { ApplicationArea = All; trigger OnValidate() begin L.Add('val ' + Format(vBo, 0, 9)); end; }
                    field(c07; vDa) { ApplicationArea = All; trigger OnValidate() begin L.Add('val ' + Format(vDa, 0, 9)); end; }
                    field(c08; vTi) { ApplicationArea = All; trigger OnValidate() begin L.Add('val ' + Format(vTi, 0, 9)); end; }
                    field(c09; vDt) { ApplicationArea = All; trigger OnValidate() begin L.Add('val ' + Format(vDt, 0, 9)); end; }
                    field(c10; vDu) { ApplicationArea = All; trigger OnValidate() begin L.Add('val ' + Format(vDu, 0, 9)); end; }
                    field(c11; vGu) { ApplicationArea = All; trigger OnValidate() begin L.Add('val ' + Format(vGu, 0, 9)); end; }
                    field(c12; vDf) { ApplicationArea = All; trigger OnValidate() begin L.Add('val ' + Format(vDf, 0, 9)); end; }
                    field(c13; vOp) { ApplicationArea = All; trigger OnValidate() begin L.Add('val ' + Format(vOp, 0, 9)); end; }
                    field(c14; vEn) { ApplicationArea = All; trigger OnValidate() begin L.Add('val ' + Format(vEn, 0, 9)); end; }
                }
            }
        }

        trigger OnOpenPage()
        begin
            vTx := 'Pre';
            vCd := 'PRE';
            vIn := 7;
            vBi := 7;
            vDe := 7.5;
            vBo := true;
            vDa := 20260102D;
            vTi := 020000T;
            vDt := CreateDateTime(20260102D, 020000T);
            vDu := 3600000;
            vGu := '{11111111-2222-3333-4444-555555555555}';
            Evaluate(vDf, '<1W>');
            vOp := vOp::Gamma;
            vEn := vEn::Gamma;
        end;
    }

    var
        L: Codeunit "LT RqM Log";
        vTx: Text;
        vCd: Code[20];
        vIn: Integer;
        vBi: BigInteger;
        vDe: Decimal;
        vBo: Boolean;
        vDa: Date;
        vTi: Time;
        vDt: DateTime;
        vDu: Duration;
        vGu: Guid;
        vDf: DateFormula;
        vOp: Option Alpha,Beta,Gamma;
        vEn: Enum "LT RqM Enum";

    trigger OnPreReport()
    begin
        case L.Which() of
            1: L.Add('report ' + Format(vTx, 0, 9));
            2: L.Add('report ' + Format(vCd, 0, 9));
            3: L.Add('report ' + Format(vIn, 0, 9));
            4: L.Add('report ' + Format(vBi, 0, 9));
            5: L.Add('report ' + Format(vDe, 0, 9));
            6: L.Add('report ' + Format(vBo, 0, 9));
            7: L.Add('report ' + Format(vDa, 0, 9));
            8: L.Add('report ' + Format(vTi, 0, 9));
            9: L.Add('report ' + Format(vDt, 0, 9));
            10: L.Add('report ' + Format(vDu, 0, 9));
            11: L.Add('report ' + Format(vGu, 0, 9));
            12: L.Add('report ' + Format(vDf, 0, 9));
            13: L.Add('report ' + Format(vOp, 0, 9));
            14: L.Add('report ' + Format(vEn, 0, 9));
        end;
    end;
}
