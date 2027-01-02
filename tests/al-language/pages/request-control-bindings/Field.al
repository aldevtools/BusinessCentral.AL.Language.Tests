report 62266 "LT RqM Field"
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
                    field(c01; R.Tx) { ApplicationArea = All; trigger OnValidate() begin L.Add('val ' + Format(R.Tx, 0, 9)); end; }
                    field(c02; R.Cd) { ApplicationArea = All; trigger OnValidate() begin L.Add('val ' + Format(R.Cd, 0, 9)); end; }
                    field(c03; R."In") { ApplicationArea = All; trigger OnValidate() begin L.Add('val ' + Format(R."In", 0, 9)); end; }
                    field(c04; R.Bi) { ApplicationArea = All; trigger OnValidate() begin L.Add('val ' + Format(R.Bi, 0, 9)); end; }
                    field(c05; R.De) { ApplicationArea = All; trigger OnValidate() begin L.Add('val ' + Format(R.De, 0, 9)); end; }
                    field(c06; R.Bo) { ApplicationArea = All; trigger OnValidate() begin L.Add('val ' + Format(R.Bo, 0, 9)); end; }
                    field(c07; R.Da) { ApplicationArea = All; trigger OnValidate() begin L.Add('val ' + Format(R.Da, 0, 9)); end; }
                    field(c08; R.Ti) { ApplicationArea = All; trigger OnValidate() begin L.Add('val ' + Format(R.Ti, 0, 9)); end; }
                    field(c09; R.Dt) { ApplicationArea = All; trigger OnValidate() begin L.Add('val ' + Format(R.Dt, 0, 9)); end; }
                    field(c10; R.Du) { ApplicationArea = All; trigger OnValidate() begin L.Add('val ' + Format(R.Du, 0, 9)); end; }
                    field(c11; R.Gu) { ApplicationArea = All; trigger OnValidate() begin L.Add('val ' + Format(R.Gu, 0, 9)); end; }
                    field(c12; R.Df) { ApplicationArea = All; trigger OnValidate() begin L.Add('val ' + Format(R.Df, 0, 9)); end; }
                    field(c13; R.Op) { ApplicationArea = All; trigger OnValidate() begin L.Add('val ' + Format(R.Op, 0, 9)); end; }
                    field(c14; R.En) { ApplicationArea = All; trigger OnValidate() begin L.Add('val ' + Format(R.En, 0, 9)); end; }
                }
            }
        }

        trigger OnOpenPage()
        begin
            R.Tx := 'Pre';
            R.Cd := 'PRE';
            R."In" := 7;
            R.Bi := 7;
            R.De := 7.5;
            R.Bo := true;
            R.Da := 20260102D;
            R.Ti := 020000T;
            R.Dt := CreateDateTime(20260102D, 020000T);
            R.Du := 3600000;
            R.Gu := '{11111111-2222-3333-4444-555555555555}';
            Evaluate(R.Df, '<1W>');
            R.Op := R.Op::Gamma;
            R.En := R.En::Gamma;
        end;
    }

    var
        R: Record "LT RqM Setup";
        L: Codeunit "LT RqM Log";

    trigger OnPreReport()
    begin
        case L.Which() of
            1: L.Add('report ' + Format(R.Tx, 0, 9));
            2: L.Add('report ' + Format(R.Cd, 0, 9));
            3: L.Add('report ' + Format(R."In", 0, 9));
            4: L.Add('report ' + Format(R.Bi, 0, 9));
            5: L.Add('report ' + Format(R.De, 0, 9));
            6: L.Add('report ' + Format(R.Bo, 0, 9));
            7: L.Add('report ' + Format(R.Da, 0, 9));
            8: L.Add('report ' + Format(R.Ti, 0, 9));
            9: L.Add('report ' + Format(R.Dt, 0, 9));
            10: L.Add('report ' + Format(R.Du, 0, 9));
            11: L.Add('report ' + Format(R.Gu, 0, 9));
            12: L.Add('report ' + Format(R.Df, 0, 9));
            13: L.Add('report ' + Format(R.Op, 0, 9));
            14: L.Add('report ' + Format(R.En, 0, 9));
        end;
    end;
}
