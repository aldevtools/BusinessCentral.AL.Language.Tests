report 62269 "LT RqM Base"
{
    ProcessingOnly = true;

    requestpage
    {
        layout
        {
            area(Content) { }
        }
    }
}

reportextension 62265 "LT RqM BaseExt" extends "LT RqM Base"
{
    requestpage
    {
        layout
        {
            addlast(Content)
            {
                group(G)
                {
                    field(c01; xTx) { ApplicationArea = All; trigger OnValidate() begin L.Add('val ' + Format(xTx, 0, 9)); end; }
                    field(c02; xCd) { ApplicationArea = All; trigger OnValidate() begin L.Add('val ' + Format(xCd, 0, 9)); end; }
                    field(c03; xIn) { ApplicationArea = All; trigger OnValidate() begin L.Add('val ' + Format(xIn, 0, 9)); end; }
                    field(c04; xBi) { ApplicationArea = All; trigger OnValidate() begin L.Add('val ' + Format(xBi, 0, 9)); end; }
                    field(c05; xDe) { ApplicationArea = All; trigger OnValidate() begin L.Add('val ' + Format(xDe, 0, 9)); end; }
                    field(c06; xBo) { ApplicationArea = All; trigger OnValidate() begin L.Add('val ' + Format(xBo, 0, 9)); end; }
                    field(c07; xDa) { ApplicationArea = All; trigger OnValidate() begin L.Add('val ' + Format(xDa, 0, 9)); end; }
                    field(c08; xTi) { ApplicationArea = All; trigger OnValidate() begin L.Add('val ' + Format(xTi, 0, 9)); end; }
                    field(c09; xDt) { ApplicationArea = All; trigger OnValidate() begin L.Add('val ' + Format(xDt, 0, 9)); end; }
                    field(c10; xDu) { ApplicationArea = All; trigger OnValidate() begin L.Add('val ' + Format(xDu, 0, 9)); end; }
                    field(c11; xGu) { ApplicationArea = All; trigger OnValidate() begin L.Add('val ' + Format(xGu, 0, 9)); end; }
                    field(c12; xDf) { ApplicationArea = All; trigger OnValidate() begin L.Add('val ' + Format(xDf, 0, 9)); end; }
                    field(c13; xOp) { ApplicationArea = All; trigger OnValidate() begin L.Add('val ' + Format(xOp, 0, 9)); end; }
                    field(c14; xEn) { ApplicationArea = All; trigger OnValidate() begin L.Add('val ' + Format(xEn, 0, 9)); end; }
                }
            }
        }

        trigger OnOpenPage()
        begin
            xTx := 'Pre';
            xCd := 'PRE';
            xIn := 7;
            xBi := 7;
            xDe := 7.5;
            xBo := true;
            xDa := 20260102D;
            xTi := 020000T;
            xDt := CreateDateTime(20260102D, 020000T);
            xDu := 3600000;
            xGu := '{11111111-2222-3333-4444-555555555555}';
            Evaluate(xDf, '<1W>');
            xOp := xOp::Gamma;
            xEn := xEn::Gamma;
        end;
    }

    var
        L: Codeunit "LT RqM Log";
        xTx: Text;
        xCd: Code[20];
        xIn: Integer;
        xBi: BigInteger;
        xDe: Decimal;
        xBo: Boolean;
        xDa: Date;
        xTi: Time;
        xDt: DateTime;
        xDu: Duration;
        xGu: Guid;
        xDf: DateFormula;
        xOp: Option Alpha,Beta,Gamma;
        xEn: Enum "LT RqM Enum";

    trigger OnPreReport()
    begin
        case L.Which() of
            1: L.Add('report ' + Format(xTx, 0, 9));
            2: L.Add('report ' + Format(xCd, 0, 9));
            3: L.Add('report ' + Format(xIn, 0, 9));
            4: L.Add('report ' + Format(xBi, 0, 9));
            5: L.Add('report ' + Format(xDe, 0, 9));
            6: L.Add('report ' + Format(xBo, 0, 9));
            7: L.Add('report ' + Format(xDa, 0, 9));
            8: L.Add('report ' + Format(xTi, 0, 9));
            9: L.Add('report ' + Format(xDt, 0, 9));
            10: L.Add('report ' + Format(xDu, 0, 9));
            11: L.Add('report ' + Format(xGu, 0, 9));
            12: L.Add('report ' + Format(xDf, 0, 9));
            13: L.Add('report ' + Format(xOp, 0, 9));
            14: L.Add('report ' + Format(xEn, 0, 9));
        end;
    end;
}
