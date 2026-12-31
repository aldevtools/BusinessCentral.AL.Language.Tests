// f..: record field whose table field has the property; c..: the property on a record field control;
// v..: the property on a report variable control
report 62225 "LT PQ Props"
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
                    field(f01; R.Oc) { ApplicationArea = All; }
                    field(f02; R.Mm) { ApplicationArea = All; }
                    field(f03; R.D0) { ApplicationArea = All; }
                    field(f04; R.D3) { ApplicationArea = All; }
                    field(f05; R.Bz) { ApplicationArea = All; }
                    field(f06; R.Nb) { ApplicationArea = All; }
                    field(f07; R.Tr) { ApplicationArea = All; }
                    field(f08; R.Iv) { ApplicationArea = All; }
                    field(f09; R.Ff) { ApplicationArea = All; }
                    field(f10; R.Cp) { ApplicationArea = All; }
                    field(c01; R.Oc2) { ApplicationArea = All; OptionCaption = 'Uno,Dos,Tres'; }
                    field(c02; R.Oc) { ApplicationArea = All; OptionCaption = 'Ex,Why,Zed'; }
                    field(c10; R.Cp) { ApplicationArea = All; Caption = 'Ctl Cap'; }
                    field(v01; vOc) { ApplicationArea = All; OptionCaption = 'Uno,Dos,Tres'; }
                    field(v02; vMm) { ApplicationArea = All; MinValue = 5; MaxValue = 10; }
                    field(v03; vD0) { ApplicationArea = All; DecimalPlaces = 0 : 0; }
                    field(v04; vD3) { ApplicationArea = All; DecimalPlaces = 3 : 3; }
                    field(v05; vBz) { ApplicationArea = All; BlankZero = true; }
                    field(v06; vNb) { ApplicationArea = All; NotBlank = true; }
                    field(v07; vTr) { ApplicationArea = All; TableRelation = "LT PQ Rel".K; }
                    field(v10; vCp) { ApplicationArea = All; Caption = 'Ctl Cap'; }
                    field(v12; vOc2) { ApplicationArea = All; }
                }
            }
        }
    }

    var
        R: Record "LT PQ Prop";
        L: Codeunit "LT PQ Log";
        vOc, vOc2 : Option Alpha,Beta,Gamma;
        vMm, vBz, vCp : Integer;
        vD0, vD3 : Decimal;
        vNb, vTr : Code[10];

    trigger OnPreReport()
    begin
        case L.Which() of
            1:
                L.Add('var ' + Format(R.Oc, 0, 9));
            2:
                L.Add('var ' + Format(R.Mm, 0, 9));
            3:
                L.Add('var ' + Format(R.D0, 0, 9));
            4:
                L.Add('var ' + Format(R.D3, 0, 9));
            5:
                L.Add('var ' + Format(R.Bz, 0, 9));
            6:
                L.Add('var ' + Format(R.Nb, 0, 9));
            7:
                L.Add('var ' + Format(R.Tr, 0, 9));
            8:
                L.Add('var ' + Format(R.Iv, 0, 9));
            9:
                L.Add('var ' + Format(R.Ff, 0, 9));
            10:
                L.Add('var ' + Format(R.Cp, 0, 9));
            11:
                L.Add('var ' + Format(R.Oc2, 0, 9));
            12:
                L.Add('var ' + Format(R.Oc, 0, 9));
            13:
                L.Add('var ' + Format(R.Cp, 0, 9));
            14:
                L.Add('var ' + Format(vOc, 0, 9));
            15:
                L.Add('var ' + Format(vMm, 0, 9));
            16:
                L.Add('var ' + Format(vD0, 0, 9));
            17:
                L.Add('var ' + Format(vD3, 0, 9));
            18:
                L.Add('var ' + Format(vBz, 0, 9));
            19:
                L.Add('var ' + Format(vNb, 0, 9));
            20:
                L.Add('var ' + Format(vTr, 0, 9));
            21:
                L.Add('var ' + Format(vCp, 0, 9));
            22:
                L.Add('var ' + Format(vOc2, 0, 9));
        end;
    end;
}
