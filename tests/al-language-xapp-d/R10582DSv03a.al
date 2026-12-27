reportextension 74223 "RPT SV03 C D3" extends "RPT SV03 M1D3"
{
    dataset
    {
        add(Head)
        {
            column(D3Col; D3Value) { }
        }
        addlast(Head)
        {
            dataitem(D3Item; Integer)
            {
                DataItemTableView = sorting(Number) where(Number = const(1));

                column(D3ItemNo; Number) { }

                trigger OnAfterGetRecord()
                begin
                    Log.Add('D3:item row');
                end;
            }
        }
        modify(Head)
        {
            trigger OnBeforePreDataItem()
            begin
                Log.Add('D3:bpre');
            end;

            trigger OnAfterPreDataItem()
            begin
                Log.Add('D3:apre');
            end;

            trigger OnBeforeAfterGetRecord()
            begin
                Log.Add('D3:bagr');
            end;

            trigger OnAfterAfterGetRecord()
            begin
                Log.Add('D3:aagr');
            end;

            trigger OnBeforePostDataItem()
            begin
                Log.Add('D3:bpost');
            end;

            trigger OnAfterPostDataItem()
            begin
                Log.Add('D3:apost');
            end;
        }
    }

    requestpage
    {
        layout
        {
            addafter(BaseOption)
            {
                field(D3Field; D3FieldValue)
                {
                    ApplicationArea = All;
                    Caption = 'D3 field';
                }
            }
        }

        trigger OnOpenPage()
        begin
            Log.Add('D3:rp open');
        end;

        trigger OnClosePage()
        begin
            Log.Add('D3:rp close');
        end;
    }

    labels
    {
        D3Label = 'D3';
    }

    trigger OnPreReport()
    begin
        D3Value := 'D3';
        Log.Add('D3:pre');
    end;

    trigger OnPostReport()
    begin
        Log.Add('D3:post');
    end;

    var
        Log: Codeunit "RPT SV Log";
        D3Value: Text;
        D3FieldValue: Boolean;
}
