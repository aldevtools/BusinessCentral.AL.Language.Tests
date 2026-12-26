reportextension 74272 "RPT SV08 B F3" extends "RPT SV08 M1D1F3"
{
    dataset
    {
        add(Head)
        {
            column(F3Col; F3Value) { }
        }
        addlast(Head)
        {
            dataitem(F3Item; Integer)
            {
                DataItemTableView = sorting(Number) where(Number = const(1));

                column(F3ItemNo; Number) { }

                trigger OnAfterGetRecord()
                begin
                    Log.Add('F3:item row');
                end;
            }
        }
        modify(Head)
        {
            trigger OnBeforePreDataItem()
            begin
                Log.Add('F3:bpre');
            end;

            trigger OnAfterPreDataItem()
            begin
                Log.Add('F3:apre');
            end;

            trigger OnBeforeAfterGetRecord()
            begin
                Log.Add('F3:bagr');
            end;

            trigger OnAfterAfterGetRecord()
            begin
                Log.Add('F3:aagr');
            end;

            trigger OnBeforePostDataItem()
            begin
                Log.Add('F3:bpost');
            end;

            trigger OnAfterPostDataItem()
            begin
                Log.Add('F3:apost');
            end;
        }
    }

    requestpage
    {
        layout
        {
            addafter(BaseOption)
            {
                field(F3Field; F3FieldValue)
                {
                    ApplicationArea = All;
                    Caption = 'F3 field';
                }
            }
        }

        trigger OnOpenPage()
        begin
            Log.Add('F3:rp open');
        end;

        trigger OnClosePage()
        begin
            Log.Add('F3:rp close');
        end;
    }

    labels
    {
        F3Label = 'F3';
    }

    trigger OnPreReport()
    begin
        F3Value := 'F3';
        Log.Add('F3:pre');
    end;

    trigger OnPostReport()
    begin
        Log.Add('F3:post');
    end;

    var
        Log: Codeunit "RPT SV Log";
        F3Value: Text;
        F3FieldValue: Boolean;
}
