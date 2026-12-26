// The header and line tables of the XTS text export tests.
table 61600 "XTS Head" { DataClassification = CustomerContent; fields { field(1; Id; Integer) { } field(2; Name; Text[30]) { } } keys { key(PK; Id) { Clustered = true; } } }
table 61601 "XTS Line" { DataClassification = CustomerContent; fields { field(1; Id; Integer) { } field(2; ParentId; Integer) { } field(3; Note; Text[30]) { } } keys { key(PK; Id) { Clustered = true; } } }
