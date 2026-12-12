reportextension 74304 "RPT SV11 E B3" extends "RPT SV11 M2B3D1F2"
{
    dataset
    {
        add(Head)
        {
            column(B3Col; B3Value) { }
        }
        addlast(Head)
        {
            dataitem(B3Item; Integer)
            {
                DataItemTableView = sorting(Number) where(Number = const(1));

                column(B3ItemNo; Number) { }

                trigger OnAfterGetRecord()
                begin
                    Log.Add('B3:item row');
                end;
            }
        }
        modify(Head)
        {
            trigger OnBeforePreDataItem()
            begin
                Log.Add('B3:bpre');
            end;

            trigger OnAfterPreDataItem()
            begin
                Log.Add('B3:apre');
            end;

            trigger OnBeforeAfterGetRecord()
            begin
                Log.Add('B3:bagr');
            end;

            trigger OnAfterAfterGetRecord()
            begin
                Log.Add('B3:aagr');
            end;

            trigger OnBeforePostDataItem()
            begin
                Log.Add('B3:bpost');
            end;

            trigger OnAfterPostDataItem()
            begin
                Log.Add('B3:apost');
            end;
        }
    }

    requestpage
    {
        layout
        {
            addafter(BaseOption)
            {
                field(B3Field; B3FieldValue)
                {
                    ApplicationArea = All;
                    Caption = 'B3 field';
                }
            }
        }

        trigger OnOpenPage()
        begin
            Log.Add('B3:rp open');
        end;

        trigger OnClosePage()
        begin
            Log.Add('B3:rp close');
        end;
    }

    labels
    {
        B3Label = 'B3';
    }

    trigger OnPreReport()
    begin
        B3Value := 'B3';
        Log.Add('B3:pre');
    end;

    trigger OnPostReport()
    begin
        Log.Add('B3:post');
    end;

    var
        Log: Codeunit "RPT SV Log";
        B3Value: Text;
        B3FieldValue: Boolean;
}
