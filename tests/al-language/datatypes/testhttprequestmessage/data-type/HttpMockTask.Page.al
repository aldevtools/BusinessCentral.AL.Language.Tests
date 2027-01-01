// local object: the test needs a page whose background task fails
page 72034 "HTTP Mock Status Task"
{
    PageType = Card;

    layout
    {
        area(Content)
        {
            field(Language; TaskLanguage)
            {
                ApplicationArea = All;
            }
            field(Seen; SeenText)
            {
                ApplicationArea = All;
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(RunTask)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    Parameters: Dictionary of [Text, Text];
                    TaskId: Integer;
                begin
                    if TaskLanguage <> 0 then
                        Parameters.Add('language', Format(TaskLanguage, 0, 9));
                    CurrPage.EnqueueBackgroundTask(TaskId, Codeunit::"HTTP Mock Status Task Worker", Parameters);
                end;
            }
        }
    }

    trigger OnPageBackgroundTaskError(TaskId: Integer; ErrorCode: Text; ErrorText: Text; ErrorCallStack: Text; var IsHandled: Boolean)
    begin
        SeenText := ErrorText + '|' + ErrorCode;
        IsHandled := true;
    end;

    var
        TaskLanguage: Integer;
        SeenText: Text;
}
