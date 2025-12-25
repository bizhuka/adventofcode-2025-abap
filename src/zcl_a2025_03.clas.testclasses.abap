*"* use this source file for your ABAP unit test classes
CLASS lcl_test DEFINITION FINAL FOR TESTING
  DURATION LONG
  RISK LEVEL HARMLESS.

  PRIVATE SECTION.
    DATA:
      mo_cut TYPE REF TO zcl_a2025_03. "Class Under Test

    METHODS:
      setup,

      "Test methods
      test_1  FOR TESTING,
      test_2  FOR TESTING,
      test_3  FOR TESTING,
      test_4  FOR TESTING,
      test_5  FOR TESTING.
ENDCLASS.


CLASS lcl_test IMPLEMENTATION.
  METHOD setup.
    mo_cut = NEW #( ).
  ENDMETHOD.

  METHOD test_1.
    mo_cut->init_tables( VALUE #( ( |987654321111111| ) ) ).
    cl_abap_unit_assert=>assert_equals(
       act = mo_cut->get_result1( )
       exp = 98 ).

    cl_abap_unit_assert=>assert_equals(
       act = mo_cut->get_result2( )
       exp = 987654321111 ).
  ENDMETHOD.

  METHOD test_2.
    mo_cut->init_tables( VALUE #( ( |811111111111119| ) ) ).
    cl_abap_unit_assert=>assert_equals(
       act = mo_cut->get_result1( )
       exp = 89 ).

    cl_abap_unit_assert=>assert_equals(
       act = mo_cut->get_result2( )
       exp = 811111111119 ).
  ENDMETHOD.

  METHOD test_3.
    mo_cut->init_tables( VALUE #( ( |234234234234278| ) ) ).
    cl_abap_unit_assert=>assert_equals(
       act = mo_cut->get_result1( )
       exp = 78 ).
    cl_abap_unit_assert=>assert_equals(
       act = mo_cut->get_result2( )
       exp = 434234234278 ).
  ENDMETHOD.

  METHOD test_4.
    mo_cut->init_tables( VALUE #( ( |818181911112111| ) ) ).
    cl_abap_unit_assert=>assert_equals(
       act = mo_cut->get_result1( )
       exp = 92 ).
    cl_abap_unit_assert=>assert_equals(
       act = mo_cut->get_result2( )
       exp = 888911112111 ).
  ENDMETHOD.

  METHOD test_5.
    mo_cut->init_tables( VALUE #( ( |987654321111111| ) ) ).
    DATA(lv_sum) = mo_cut->get_result1( ).

    mo_cut->init_tables( VALUE #( ( |811111111111119| ) ) ).
    lv_sum += mo_cut->get_result1( ).

    mo_cut->init_tables( VALUE #( ( |234234234234278| ) ) ).
    lv_sum += mo_cut->get_result1( ).

    mo_cut->init_tables( VALUE #( ( |818181911112111| ) ) ).
    lv_sum += mo_cut->get_result1( ).

    cl_abap_unit_assert=>assert_equals(
       act = lv_sum
       exp = 357 ).

  ENDMETHOD.
ENDCLASS.
