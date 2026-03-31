table 50105 "Shp Flr Prod. Order Visibility"
{
    DataClassification = CustomerContent;
    Caption = 'Production Order Visibility';
    DrillDownPageId = "Prod. Order Visibility List";
    LookupPageId = "Prod. Order Visibility List";

    fields
    {
        field(1; "Group Code"; Code[20])
        {
            DataClassification = CustomerContent;
            Caption = 'Group Code';
            TableRelation = "Shop Floor Employee Group";
        }
        field(2; "Production Order No."; Code[20])
        {
            DataClassification = CustomerContent;
            Caption = 'Production Order No.';
            TableRelation = "Production Order"."No." where(Status = filter(Released));
        }
        field(3; "Routing No."; Code[20])
        {
            DataClassification = CustomerContent;
            Caption = 'Routing No.';
            TableRelation = "Routing Header";
        }
        field(4; "Operation No."; Code[20])
        {
            DataClassification = CustomerContent;
            Caption = 'Operation No.';
            TableRelation = "Routing Line"."Operation No." where("Routing No." = field("Routing No."));
        }
        field(5; "Work Center No."; Code[20])
        {
            DataClassification = CustomerContent;
            Caption = 'Work Center No.';
            TableRelation = "Work Center";
        }
    }

    keys
    {
        key(PK; "Group Code", "Production Order No.", "Routing No.", "Operation No.")
        {
            Clustered = true;
        }
        key(ProductionOrder; "Production Order No.")
        {
        }
        key(WorkCenter; "Work Center No.")
        {
        }
    }
}