page 50118 "Quality Test Registration"
{
    PageType = Card;
    ApplicationArea = All;
    UsageCategory = Tasks;
    SourceTable = "Quality Test Result";
    Caption = 'Quality Test Registration';

    layout
    {
        area(Content)
        {
            group(General)
            {
                Caption = 'General';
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
                field("Test Code"; Rec."Test Code")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the quality test code.';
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
            }

            group(Results)
            {
                Caption = 'Results';
                field("Result Type"; Rec."Result Type")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the type of test result.';

                    trigger OnValidate()
                    begin
                        CurrPage.Update();
                    end;
                }

                group(PassFailGroup)
                {
                    Caption = 'Pass/Fail';
                    Visible = Rec."Result Type" = Rec."Result Type"::"Pass/Fail";
                    field("Pass/Fail Result"; Rec."Pass/Fail Result")
                    {
                        ApplicationArea = All;
                        ToolTip = 'Specifies whether the test passed or failed.';
                    }
                }



                group(MeasuredGroup)
                {
                    Caption = 'Measured';
                    Visible = Rec."Result Type" = Rec."Result Type"::Measured;
                    field("Measured Value"; Rec."Measured Value")
                    {
                        ApplicationArea = All;
                        ToolTip = 'Specifies the measured value.';

                        trigger OnValidate()
                        begin
                        end;
                    }
                    field("Within Tolerance"; Rec."Within Tolerance")
                    {
                        ApplicationArea = All;
                        ToolTip = 'Indicates whether the measured value is within tolerance.';
                    }
                }

                field("Comments"; Rec."Comments")
                {
                    ApplicationArea = All;
                    ToolTip = 'Enter any comments about the test.';
                }
            }

            group(Media)
            {
                Caption = 'Media';
                field(Picture; Rec.Picture)
                {
                    ApplicationArea = All;
                    ToolTip = 'Attach a picture documenting the test results.';
                }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(CapturePicture)
            {
                ApplicationArea = All;
                Caption = 'Capture Picture';
                Image = Picture;
                ToolTip = 'Capture a picture using your device camera.';

                trigger OnAction()
                begin
                end;
            }
            action(CompleteTest)
            {
                ApplicationArea = All;
                Caption = 'Complete Test';
                Image = Complete;
                ToolTip = 'Save and complete the quality test.';

                trigger OnAction()
                begin
                    if Confirm('Are you sure you want to complete this quality test?') then begin
                        Rec.Modify(true);
                        Message('Quality test completed successfully.');
                        CurrPage.Close();
                    end;
                end;
            }
        }
    }

    procedure SetTestParameters(ProductionOrderNo: Code[20]; OperationNo: Code[20]; TestCode: Code[20]; ItemNo: Code[20]; SerialNo: Code[50])
    begin
        Rec.Init();
        Rec."Production Order No." := ProductionOrderNo;
        Rec."Operation No." := OperationNo;
        Rec."Test Code" := TestCode;
        Rec."Item No." := ItemNo;
        Rec."Serial No." := SerialNo;
    end;
}