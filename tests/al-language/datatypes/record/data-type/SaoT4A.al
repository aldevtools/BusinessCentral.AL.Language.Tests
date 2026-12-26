// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-table-ext-object
// Scope: in-scope
// One of the table extensions of "SAO T4 Three" (63001-63004 in SaoTables.al); see SaoOrderTests.al for the facts.

tableextension 63017 "SAO T4 C" extends "SAO T4 Three"
{
    fields
    {
        modify(Watched)
        {
            trigger OnBeforeValidate()
            var
                Log: Codeunit "SAO Log";
            begin
                Log.Add('63017-before');
            end;

            trigger OnAfterValidate()
            var
                Log: Codeunit "SAO Log";
            begin
                Log.Add('63017-after');
            end;
        }
        modify(Plain)
        {
            trigger OnBeforeValidate()
            var
                Log: Codeunit "SAO Log";
            begin
                Log.Add('63017-before');
            end;

            trigger OnAfterValidate()
            var
                Log: Codeunit "SAO Log";
            begin
                Log.Add('63017-after');
            end;
        }
    }

    trigger OnBeforeInsert()
    var
        Log: Codeunit "SAO Log";
    begin
        Log.Add('63017-beforeInsert');
    end;

    trigger OnInsert()
    var
        Log: Codeunit "SAO Log";
    begin
        Log.Add('63017-insert');
    end;

    trigger OnAfterInsert()
    var
        Log: Codeunit "SAO Log";
    begin
        Log.Add('63017-afterInsert');
    end;

    trigger OnBeforeModify()
    var
        Log: Codeunit "SAO Log";
    begin
        Log.Add('63017-beforeModify');
    end;

    trigger OnModify()
    var
        Log: Codeunit "SAO Log";
    begin
        Log.Add('63017-modify');
    end;

    trigger OnAfterModify()
    var
        Log: Codeunit "SAO Log";
    begin
        Log.Add('63017-afterModify');
    end;

    trigger OnBeforeDelete()
    var
        Log: Codeunit "SAO Log";
    begin
        Log.Add('63017-beforeDelete');
    end;

    trigger OnDelete()
    var
        Log: Codeunit "SAO Log";
    begin
        Log.Add('63017-delete');
    end;

    trigger OnAfterDelete()
    var
        Log: Codeunit "SAO Log";
    begin
        Log.Add('63017-afterDelete');
    end;

    trigger OnBeforeRename()
    var
        Log: Codeunit "SAO Log";
    begin
        Log.Add('63017-beforeRename');
    end;

    trigger OnRename()
    var
        Log: Codeunit "SAO Log";
    begin
        Log.Add('63017-rename');
    end;

    trigger OnAfterRename()
    var
        Log: Codeunit "SAO Log";
    begin
        Log.Add('63017-afterRename');
    end;
}
