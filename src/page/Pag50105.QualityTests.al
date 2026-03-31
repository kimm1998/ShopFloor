page 50105 "Quality Tests results"
{
    PageType = list;
    ApplicationArea = All;
    UsageCategory = Lists;
    SourceTable = "Quality Test Result Header";
    Caption = 'Test de Qualité Resultas';
    CardPageId = "Quality Test Result Card"; 
    Editable = true;
    InsertAllowed = false;
    DeleteAllowed = false;

    layout
    {
        area(Content)
        {
            repeater(Group)
            {
                field("Entry No."; Rec."Entry No.")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the entry number.';
                }
                field("Production Order No."; Rec."Production Order No.")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the production order number.';
                }
                field("Operation No."; Rec."Operation No.")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the operation number.';
                }
                field("Item No."; Rec."Item No.")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the item being tested.';
                }
                field("Serial No."; Rec."Serial No.")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the serial number of the item being tested.';

                }
                field("Test Date"; Rec."Test Date")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the test date.';
                    Visible = false;
                }
                field("Tested By"; Rec."Tested By")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies who performed the test.';
                    Visible = false;
                }
                
            }
        }
    }

    actions
    {
        area(Processing)
        {
            
        }

    }

    trigger OnOpenPage()
    begin
    end;
}