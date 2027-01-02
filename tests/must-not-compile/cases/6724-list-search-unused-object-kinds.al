// @depends
// @expect AL0192 | The return value must be used for the method 'Contains'
// @expect AL0192 | The return value must be used for the method 'IndexOf'
// @expect AL0192 | The return value must be used for the method 'LastIndexOf'
// @expect AL0192 | The return value must be used for the method 'Contains'
// @expect AL0192 | The return value must be used for the method 'IndexOf'
// @expect AL0192 | The return value must be used for the method 'LastIndexOf'
// @expect AL0192 | The return value must be used for the method 'Contains'
// @expect AL0192 | The return value must be used for the method 'IndexOf'
// @expect AL0192 | The return value must be used for the method 'LastIndexOf'
// @expect AL0192 | The return value must be used for the method 'Contains'
// @expect AL0192 | The return value must be used for the method 'IndexOf'
// @expect AL0192 | The return value must be used for the method 'LastIndexOf'
// @expect AL0192 | The return value must be used for the method 'Contains'
// @expect AL0192 | The return value must be used for the method 'IndexOf'
// @expect AL0192 | The return value must be used for the method 'LastIndexOf'
// @expect AL0192 | The return value must be used for the method 'Contains'
// @expect AL0192 | The return value must be used for the method 'IndexOf'
// @expect AL0192 | The return value must be used for the method 'LastIndexOf'
// @expect AL0192 | The return value must be used for the method 'Contains'
// @expect AL0192 | The return value must be used for the method 'IndexOf'
// A List search called as a statement in the code of each object and routine kind (al-runner issue 12930).
table 53927 "MNC LSU Tab2" { fields { field(1; Id; Integer) { trigger OnValidate() var L: List of [Integer]; begin L.Contains(1); end; } } trigger OnInsert() var L: List of [Integer]; begin L.IndexOf(1); end; procedure P() var L: List of [Integer]; begin L.LastIndexOf(1); end; }
tableextension 53927 "MNC LSU Tab2 Ext" extends "MNC LSU Tab2" { trigger OnAfterInsert() var L: List of [Integer]; begin L.Contains(1); end; procedure Q() var L: List of [Integer]; begin L.IndexOf(1); end; }
page 53927 "MNC LSU Page" { SourceTable = "MNC LSU Tab2"; layout { area(Content) { field(Id; Rec.Id) { ApplicationArea = All; trigger OnValidate() var L: List of [Integer]; begin L.LastIndexOf(1); end; } } } actions { area(Processing) { action(Go) { ApplicationArea = All; trigger OnAction() var L: List of [Integer]; begin L.Contains(1); end; } } } trigger OnOpenPage() var L: List of [Integer]; begin L.IndexOf(1); end; }
pageextension 53927 "MNC LSU Page Ext" extends "MNC LSU Page" { trigger OnOpenPage() var L: List of [Integer]; begin L.LastIndexOf(1); end; }
report 53927 "MNC LSU Report" { ProcessingOnly = true; dataset { dataitem(D; "MNC LSU Tab2") { trigger OnAfterGetRecord() var L: List of [Integer]; begin L.Contains(1); end; } } requestpage { trigger OnOpenPage() var L: List of [Integer]; begin L.IndexOf(1); end; } trigger OnPreReport() var L: List of [Integer]; begin L.LastIndexOf(1); end; }
xmlport 53927 "MNC LSU XmlPort" { schema { textelement(Root) { trigger OnBeforePassVariable() var L: List of [Integer]; begin L.Contains(1); end; } } }
query 53927 "MNC LSU Query" { elements { dataitem(D; "MNC LSU Tab2") { column(Id; Id) { } } } trigger OnBeforeOpen() var L: List of [Integer]; begin L.IndexOf(1); end; }
codeunit 53927 "MNC LSU Kinds" { trigger OnRun() var L: List of [Integer]; begin L.LastIndexOf(1); end; local procedure A() var L: List of [Integer]; begin L.Contains(1); end; internal procedure B() var L: List of [Integer]; begin L.IndexOf(1); end; [TryFunction] procedure C() var L: List of [Integer]; begin L.LastIndexOf(1); end; [EventSubscriber(ObjectType::Table, Database::"MNC LSU Tab2", 'OnAfterInsertEvent', '', false, false)] local procedure D() var L: List of [Integer]; begin L.Contains(1); end; }
codeunit 53928 "MNC LSU Test" { Subtype = Test; [Test] procedure T() var L: List of [Integer]; begin L.IndexOf(1); end; }
