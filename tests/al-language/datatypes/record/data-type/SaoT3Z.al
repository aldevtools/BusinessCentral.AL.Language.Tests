// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-table-ext-object
// Scope: in-scope
// One of the table extensions of "SAO T3 Id File Vs Name" (63001-63004 in SaoTables.al); see SaoOrderTests.al for the facts.

tableextension 63015 "SAO T3 A" extends "SAO T3 Id File Vs Name"
{
    fields
    {
        modify(Watched)
        {
            trigger OnBeforeValidate()
            var
                Log: Codeunit "SAO Log";
            begin
                Log.Add('63015-before');
            end;

            trigger OnAfterValidate()
            var
                Log: Codeunit "SAO Log";
            begin
                Log.Add('63015-after');
            end;
        }
        modify(Plain)
        {
            trigger OnBeforeValidate()
            var
                Log: Codeunit "SAO Log";
            begin
                Log.Add('63015-before');
            end;

            trigger OnAfterValidate()
            var
                Log: Codeunit "SAO Log";
            begin
                Log.Add('63015-after');
            end;
        }
    }

    trigger OnBeforeInsert()
    var
        Log: Codeunit "SAO Log";
    begin
        Log.Add('63015-beforeInsert');
    end;

    trigger OnInsert()
    var
        Log: Codeunit "SAO Log";
    begin
        Log.Add('63015-insert');
    end;

    trigger OnAfterInsert()
    var
        Log: Codeunit "SAO Log";
    begin
        Log.Add('63015-afterInsert');
    end;

    trigger OnBeforeModify()
    var
        Log: Codeunit "SAO Log";
    begin
        Log.Add('63015-beforeModify');
    end;

    trigger OnModify()
    var
        Log: Codeunit "SAO Log";
    begin
        Log.Add('63015-modify');
    end;

    trigger OnAfterModify()
    var
        Log: Codeunit "SAO Log";
    begin
        Log.Add('63015-afterModify');
    end;

    trigger OnBeforeDelete()
    var
        Log: Codeunit "SAO Log";
    begin
        Log.Add('63015-beforeDelete');
    end;

    trigger OnDelete()
    var
        Log: Codeunit "SAO Log";
    begin
        Log.Add('63015-delete');
    end;

    trigger OnAfterDelete()
    var
        Log: Codeunit "SAO Log";
    begin
        Log.Add('63015-afterDelete');
    end;

    trigger OnBeforeRename()
    var
        Log: Codeunit "SAO Log";
    begin
        Log.Add('63015-beforeRename');
    end;

    trigger OnRename()
    var
        Log: Codeunit "SAO Log";
    begin
        Log.Add('63015-rename');
    end;

    trigger OnAfterRename()
    var
        Log: Codeunit "SAO Log";
    begin
        Log.Add('63015-afterRename');
    end;
}
