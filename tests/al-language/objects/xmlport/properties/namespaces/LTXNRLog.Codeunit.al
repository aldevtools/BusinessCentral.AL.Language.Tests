// local object: what the triggers of the import ports received
codeunit 69523 "LT XNR Log"
{
    SingleInstance = true;

    var
        All: TextBuilder;

    procedure Add(Name: Text; Value: Text)
    begin
        All.Append(Name + '=' + Value + ';');
    end;

    procedure Take() Result: Text
    begin
        Result := All.ToText();
        All.Clear();
    end;
}
