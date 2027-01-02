reportextension 74305 "RPT SV11 G D1" extends "RPT SV11 M2B3D1F2"
{
    dataset
    {
        add(Head)
        {
            column(D1Col; D1Value) { }
        }
        addlast(Head)
        {
            dataitem(D1Item; Integer)
            {
                DataItemTableView = sorting(Number) where(Number = const(1));

                column(D1ItemNo; Number) { }

                trigger OnAfterGetRecord()
                begin
                    Log.Add('D1:item row');
                end;
            }
        }
        modify(Head)
        {
            trigger OnBeforePreDataItem()
            begin
                Log.Add('D1:bpre');
            end;

            trigger OnAfterPreDataItem()
            begin
                Log.Add('D1:apre');
            end;

            trigger OnBeforeAfterGetRecord()
            begin
                Log.Add('D1:bagr');
            end;

            trigger OnAfterAfterGetRecord()
            begin
                Log.Add('D1:aagr');
            end;

            trigger OnBeforePostDataItem()
            begin
                Log.Add('D1:bpost');
            end;

            trigger OnAfterPostDataItem()
            begin
                Log.Add('D1:apost');
            end;
        }
    }

    requestpage
    {
        layout
        {
            addafter(BaseOption)
            {
                field(D1Field; D1FieldValue)
                {
                    ApplicationArea = All;
                    Caption = 'D1 field';
                }
            }
        }

        trigger OnOpenPage()
        begin
            Log.Add('D1:rp open');
        end;

        trigger OnClosePage()
        begin
            Log.Add('D1:rp close');
        end;
    }

    labels
    {
        D1Label = 'D1';
    }

    trigger OnPreReport()
    begin
        D1Value := 'D1';
        Log.Add('D1:pre');
    end;

    trigger OnPostReport()
    begin
        Log.Add('D1:post');
    end;

    var
        Log: Codeunit "RPT SV Log";
        D1Value: Text;
        D1FieldValue: Boolean;
}
