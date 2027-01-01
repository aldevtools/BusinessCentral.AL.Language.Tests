reportextension 74300 "RPT SV11 B M1" extends "RPT SV11 M2B3D1F2"
{
    dataset
    {
        add(Head)
        {
            column(M1Col; M1Value) { }
        }
        addlast(Head)
        {
            dataitem(M1Item; Integer)
            {
                DataItemTableView = sorting(Number) where(Number = const(1));

                column(M1ItemNo; Number) { }

                trigger OnAfterGetRecord()
                begin
                    Log.Add('M1:item row');
                end;
            }
        }
        modify(Head)
        {
            trigger OnBeforePreDataItem()
            begin
                Log.Add('M1:bpre');
            end;

            trigger OnAfterPreDataItem()
            begin
                Log.Add('M1:apre');
            end;

            trigger OnBeforeAfterGetRecord()
            begin
                Log.Add('M1:bagr');
            end;

            trigger OnAfterAfterGetRecord()
            begin
                Log.Add('M1:aagr');
            end;

            trigger OnBeforePostDataItem()
            begin
                Log.Add('M1:bpost');
            end;

            trigger OnAfterPostDataItem()
            begin
                Log.Add('M1:apost');
            end;
        }
    }

    requestpage
    {
        layout
        {
            addafter(BaseOption)
            {
                field(M1Field; M1FieldValue)
                {
                    ApplicationArea = All;
                    Caption = 'M1 field';
                }
            }
        }

        trigger OnOpenPage()
        begin
            Log.Add('M1:rp open');
        end;

        trigger OnClosePage()
        begin
            Log.Add('M1:rp close');
        end;
    }

    labels
    {
        M1Label = 'M1';
    }

    trigger OnPreReport()
    begin
        M1Value := 'M1';
        Log.Add('M1:pre');
    end;

    trigger OnPostReport()
    begin
        Log.Add('M1:post');
    end;

    var
        Log: Codeunit "RPT SV Log";
        M1Value: Text;
        M1FieldValue: Boolean;
}
