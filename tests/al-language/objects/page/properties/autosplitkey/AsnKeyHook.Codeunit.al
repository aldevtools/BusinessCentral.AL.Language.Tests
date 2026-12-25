// Carries a command from a test into the next OnValidate or page action of the "ASN Key Line" objects.
codeunit 94400 "ASN Key Hook"
{
    SingleInstance = true;

    var
        FieldCommand: Text;
        ActionCommand: Text;
        UpdatePage: Boolean;

    procedure Reset()
    begin
        FieldCommand := '';
        ActionCommand := '';
        UpdatePage := false;
    end;

    procedure SetField(Command: Text)
    begin
        FieldCommand := Command;
    end;

    procedure TakeField() Command: Text
    begin
        Command := FieldCommand;
        FieldCommand := '';
    end;

    procedure SetAction(Command: Text)
    begin
        ActionCommand := Command;
    end;

    procedure ActionCommands(): List of [Text]
    begin
        exit(ActionCommand.Split(','));
    end;

    procedure SetPageUpdate()
    begin
        UpdatePage := true;
    end;

    procedure TakePageUpdate() Result: Boolean
    begin
        Result := UpdatePage;
        UpdatePage := false;
    end;
}
