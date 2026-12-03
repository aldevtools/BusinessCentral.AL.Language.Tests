// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-table-ext-object
// Scope: in-scope
// One of the table extensions of "SAO T1 Id Vs Name File" (63001-63004 in SaoTables.al); see SaoOrderTests.al for the facts.

tableextension 63011 "SAO T1 A" extends "SAO T1 Id Vs Name File"
{
    fields
    {
        modify(Watched)
        {
            trigger OnBeforeValidate()
            var
                Log: Codeunit "SAO Log";
            begin
                Log.Add('63011-before');
            end;

            trigger OnAfterValidate()
            var
                Log: Codeunit "SAO Log";
            begin
                Log.Add('63011-after');
            end;
        }
        modify(Plain)
        {
            trigger OnBeforeValidate()
            var
                Log: Codeunit "SAO Log";
            begin
                Log.Add('63011-before');
            end;

            trigger OnAfterValidate()
            var
                Log: Codeunit "SAO Log";
            begin
                Log.Add('63011-after');
            end;
        }
    }

    trigger OnBeforeInsert()
    var
        Log: Codeunit "SAO Log";
    begin
        Log.Add('63011-beforeInsert');
    end;

    trigger OnInsert()
    var
        Log: Codeunit "SAO Log";
    begin
        Log.Add('63011-insert');
    end;

    trigger OnAfterInsert()
    var
        Log: Codeunit "SAO Log";
    begin
        Log.Add('63011-afterInsert');
    end;

    trigger OnBeforeModify()
    var
        Log: Codeunit "SAO Log";
    begin
        Log.Add('63011-beforeModify');
    end;

    trigger OnModify()
    var
        Log: Codeunit "SAO Log";
    begin
        Log.Add('63011-modify');
    end;

    trigger OnAfterModify()
    var
        Log: Codeunit "SAO Log";
    begin
        Log.Add('63011-afterModify');
    end;

    trigger OnBeforeDelete()
    var
        Log: Codeunit "SAO Log";
    begin
        Log.Add('63011-beforeDelete');
    end;

    trigger OnDelete()
    var
        Log: Codeunit "SAO Log";
    begin
        Log.Add('63011-delete');
    end;

    trigger OnAfterDelete()
    var
        Log: Codeunit "SAO Log";
    begin
        Log.Add('63011-afterDelete');
    end;

    trigger OnBeforeRename()
    var
        Log: Codeunit "SAO Log";
    begin
        Log.Add('63011-beforeRename');
    end;

    trigger OnRename()
    var
        Log: Codeunit "SAO Log";
    begin
        Log.Add('63011-rename');
    end;

    trigger OnAfterRename()
    var
        Log: Codeunit "SAO Log";
    begin
        Log.Add('63011-afterRename');
    end;
}
