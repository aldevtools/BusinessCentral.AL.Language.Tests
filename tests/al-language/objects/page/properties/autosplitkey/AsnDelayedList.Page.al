page 94399 "ASN Delayed List"
{
    PageType = List;
    SourceTable = "ASN Row";
    AutoSplitKey = true;
    DelayedInsert = true;

    layout
    {
        area(Content)
        {
            repeater(Lines)
            {
                field("Line No."; Rec."Line No.") { ApplicationArea = All; }
                field(Name; Rec.Name)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    var
                        Hook: Codeunit "ASN Row Hook";
                    begin
                        if Hook.TakePageUpdate() then
                            CurrPage.Update();
                    end;
                }
                field(Tag; Rec.Tag) { ApplicationArea = All; }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(RunCmd)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    Hook: Codeunit "ASN Row Hook";
                    Command: Text;
                begin
                    foreach Command in Hook.ActionCommands() do
                        case Command of
                            'UPD':
                                CurrPage.Update(false);
                            'UPDT':
                                CurrPage.Update(true);
                            'NOP':
                                ;
                            else
                                Rec.Apply(Rec, Command);
                        end;
                end;
            }
        }
    }
}
