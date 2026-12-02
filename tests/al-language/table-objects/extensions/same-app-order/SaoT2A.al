// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-table-ext-object
// Scope: in-scope
// One of the table extensions of "SAO T2 Id Name Vs File" (63001-63004 in SaoTables.al); see SaoOrderTests.al for the facts.

tableextension 63013 "SAO T2 B" extends "SAO T2 Id Name Vs File"
{
    fields
    {
        modify(Watched)
        {
            trigger OnBeforeValidate()
            var
                Log: Codeunit "SAO Log";
            begin
                Log.Add('63013-before');
            end;

            trigger OnAfterValidate()
            var
                Log: Codeunit "SAO Log";
            begin
                Log.Add('63013-after');
            end;
        }
        modify(Plain)
        {
            trigger OnBeforeValidate()
            var
                Log: Codeunit "SAO Log";
            begin
                Log.Add('63013-before');
            end;

            trigger OnAfterValidate()
            var
                Log: Codeunit "SAO Log";
            begin
                Log.Add('63013-after');
            end;
        }
    }

    trigger OnBeforeInsert()
    var
        Log: Codeunit "SAO Log";
    begin
        Log.Add('63013-beforeInsert');
    end;

    trigger OnInsert()
    var
        Log: Codeunit "SAO Log";
    begin
        Log.Add('63013-insert');
    end;

    trigger OnAfterInsert()
    var
        Log: Codeunit "SAO Log";
    begin
        Log.Add('63013-afterInsert');
    end;

    trigger OnBeforeModify()
    var
        Log: Codeunit "SAO Log";
    begin
        Log.Add('63013-beforeModify');
    end;

    trigger OnModify()
    var
        Log: Codeunit "SAO Log";
    begin
        Log.Add('63013-modify');
    end;

    trigger OnAfterModify()
    var
        Log: Codeunit "SAO Log";
    begin
        Log.Add('63013-afterModify');
    end;

    trigger OnBeforeDelete()
    var
        Log: Codeunit "SAO Log";
    begin
        Log.Add('63013-beforeDelete');
    end;

    trigger OnDelete()
    var
        Log: Codeunit "SAO Log";
    begin
        Log.Add('63013-delete');
    end;

    trigger OnAfterDelete()
    var
        Log: Codeunit "SAO Log";
    begin
        Log.Add('63013-afterDelete');
    end;

    trigger OnBeforeRename()
    var
        Log: Codeunit "SAO Log";
    begin
        Log.Add('63013-beforeRename');
    end;

    trigger OnRename()
    var
        Log: Codeunit "SAO Log";
    begin
        Log.Add('63013-rename');
    end;

    trigger OnAfterRename()
    var
        Log: Codeunit "SAO Log";
    begin
        Log.Add('63013-afterRename');
    end;
}
