/* Integration example for a CubeMX Black Pill STM32F401RCT6 project with external 3.3 V FT232 USB-UART.
 * USART1 asynchronous, 115200 baud, 8N1, no flow control; PA9 TX, PA10 RX.
 * Copy hil_protocol.c/.h into application sources. Call hil_uart_init() after
 * MX_USART1_UART_Init(); call hil_uart_poll() repeatedly in main while loop.
 * This adapter requires the board-generated STM32F4 HAL and is not flashed.
 * DO NOT use it as hard real-time firmware; blocking TX is for initial bench.
 */
#include "main.h"
#include "hil_protocol.h"
extern UART_HandleTypeDef huart1;
static HilParser parser;
static HilController controller;
void hil_uart_init(void){parser=(HilParser){0};hil_controller_init(&controller,0.010f);}
void hil_uart_poll(void){
 uint8_t byte,tx[HIL_SIZE];HilFrame req,resp;
 if(HAL_UART_Receive(&huart1,&byte,1,1)==HAL_OK && hil_feed(&parser,byte,&req) && hil_reply(&controller,&req,&resp)){
   hil_encode(&resp,tx);(void)HAL_UART_Transmit(&huart1,tx,HIL_SIZE,20);
 }
}

