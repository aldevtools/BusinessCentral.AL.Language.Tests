reportextension 74282 "RPT SV09 D M3" extends "RPT SV09 M3B1F1"
{
    dataset
    {
        add(Head)
        {
            column(M3Col; M3Value) { }
        }
        addlast(Head)
        {
            dataitem(M3Item; Integer)
            {
                DataItemTableView = sorting(Number) where(Number = const(1));

                column(M3ItemNo; Number) { }

                trigger OnAfterGetRecord()
                begin
                    Log.Add('M3:item row');
                end;
            }
        }
        modify(Head)
        {
            trigger OnBeforePreDataItem()
            begin
                Log.Add('M3:bpre');
            end;

            trigger OnAfterPreDataItem()
            begin
                Log.Add('M3:apre');
            end;

            trigger OnBeforeAfterGetRecord()
            begin
                Log.Add('M3:bagr');
            end;

            trigger OnAfterAfterGetRecord()
            begin
                Log.Add('M3:aagr');
            end;

            trigger OnBeforePostDataItem()
            begin
                Log.Add('M3:bpost');
            end;

            trigger OnAfterPostDataItem()
            begin
                Log.Add('M3:apost');
            end;
        }
    }

    requestpage
    {
        layout
        {
            addafter(BaseOption)
            {
                field(M3Field; M3FieldValue)
                {
                    ApplicationArea = All;
                    Caption = 'M3 field';
                }
            }
        }

        trigger OnOpenPage()
        begin
            Log.Add('M3:rp open');
        end;

        trigger OnClosePage()
        begin
            Log.Add('M3:rp close');
        end;
    }

    labels
    {
        M3Label = 'M3';
    }

    trigger OnPreReport()
    begin
        M3Value := 'M3';
        Log.Add('M3:pre');
    end;

    trigger OnPostReport()
    begin
        Log.Add('M3:post');
    end;

    var
        Log: Codeunit "RPT SV Log";
        M3Value: Text;
        M3FieldValue: Boolean;
}
