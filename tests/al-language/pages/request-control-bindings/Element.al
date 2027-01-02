report 62267 "LT RqM Element"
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
                    field(c01; aTx[2]) { ApplicationArea = All; trigger OnValidate() begin L.Add('val ' + Format(aTx[2], 0, 9)); end; }
                    field(c02; aCd[2]) { ApplicationArea = All; trigger OnValidate() begin L.Add('val ' + Format(aCd[2], 0, 9)); end; }
                    field(c03; aIn[2]) { ApplicationArea = All; trigger OnValidate() begin L.Add('val ' + Format(aIn[2], 0, 9)); end; }
                    field(c04; aBi[2]) { ApplicationArea = All; trigger OnValidate() begin L.Add('val ' + Format(aBi[2], 0, 9)); end; }
                    field(c05; aDe[2]) { ApplicationArea = All; trigger OnValidate() begin L.Add('val ' + Format(aDe[2], 0, 9)); end; }
                    field(c06; aBo[2]) { ApplicationArea = All; trigger OnValidate() begin L.Add('val ' + Format(aBo[2], 0, 9)); end; }
                    field(c07; aDa[2]) { ApplicationArea = All; trigger OnValidate() begin L.Add('val ' + Format(aDa[2], 0, 9)); end; }
                    field(c08; aTi[2]) { ApplicationArea = All; trigger OnValidate() begin L.Add('val ' + Format(aTi[2], 0, 9)); end; }
                    field(c09; aDt[2]) { ApplicationArea = All; trigger OnValidate() begin L.Add('val ' + Format(aDt[2], 0, 9)); end; }
                    field(c10; aDu[2]) { ApplicationArea = All; trigger OnValidate() begin L.Add('val ' + Format(aDu[2], 0, 9)); end; }
                    field(c11; aGu[2]) { ApplicationArea = All; trigger OnValidate() begin L.Add('val ' + Format(aGu[2], 0, 9)); end; }
                    field(c12; aDf[2]) { ApplicationArea = All; trigger OnValidate() begin L.Add('val ' + Format(aDf[2], 0, 9)); end; }
                    field(c13; aOp[2]) { ApplicationArea = All; trigger OnValidate() begin L.Add('val ' + Format(aOp[2], 0, 9)); end; }
                    field(c14; aEn[2]) { ApplicationArea = All; trigger OnValidate() begin L.Add('val ' + Format(aEn[2], 0, 9)); end; }
                }
            }
        }

        trigger OnOpenPage()
        begin
            aTx[2] := 'Pre';
            aCd[2] := 'PRE';
            aIn[2] := 7;
            aBi[2] := 7;
            aDe[2] := 7.5;
            aBo[2] := true;
            aDa[2] := 20260102D;
            aTi[2] := 020000T;
            aDt[2] := CreateDateTime(20260102D, 020000T);
            aDu[2] := 3600000;
            aGu[2] := '{11111111-2222-3333-4444-555555555555}';
            Evaluate(aDf[2], '<1W>');
            aOp[2] := aOp[2]::Gamma;
            aEn[2] := aEn[2]::Gamma;
        end;
    }

    var
        L: Codeunit "LT RqM Log";
        aTx: array[2] of Text;
        aCd: array[2] of Code[20];
        aIn: array[2] of Integer;
        aBi: array[2] of BigInteger;
        aDe: array[2] of Decimal;
        aBo: array[2] of Boolean;
        aDa: array[2] of Date;
        aTi: array[2] of Time;
        aDt: array[2] of DateTime;
        aDu: array[2] of Duration;
        aGu: array[2] of Guid;
        aDf: array[2] of DateFormula;
        aOp: array[2] of Option Alpha,Beta,Gamma;
        aEn: array[2] of Enum "LT RqM Enum";

    trigger OnPreReport()
    begin
        case L.Which() of
            1: L.Add('report ' + Format(aTx[2], 0, 9));
            2: L.Add('report ' + Format(aCd[2], 0, 9));
            3: L.Add('report ' + Format(aIn[2], 0, 9));
            4: L.Add('report ' + Format(aBi[2], 0, 9));
            5: L.Add('report ' + Format(aDe[2], 0, 9));
            6: L.Add('report ' + Format(aBo[2], 0, 9));
            7: L.Add('report ' + Format(aDa[2], 0, 9));
            8: L.Add('report ' + Format(aTi[2], 0, 9));
            9: L.Add('report ' + Format(aDt[2], 0, 9));
            10: L.Add('report ' + Format(aDu[2], 0, 9));
            11: L.Add('report ' + Format(aGu[2], 0, 9));
            12: L.Add('report ' + Format(aDf[2], 0, 9));
            13: L.Add('report ' + Format(aOp[2], 0, 9));
            14: L.Add('report ' + Format(aEn[2], 0, 9));
        end;
    end;
}
