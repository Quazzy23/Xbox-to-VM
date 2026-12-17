using System;
using System.Net;
using System.Net.Sockets;
using System.Runtime.InteropServices;

class XboxReceiver
{
    const uint VJD_ID = 1;
    const int PORT = 55155;

    [DllImport("vJoyInterface.dll", CallingConvention = CallingConvention.Cdecl)]
    static extern bool vJoyEnabled();

    [DllImport("vJoyInterface.dll", CallingConvention = CallingConvention.Cdecl)]
    static extern bool AcquireVJD(uint rID);

    [DllImport("vJoyInterface.dll", CallingConvention = CallingConvention.Cdecl)]
    static extern void ResetVJD(uint rID);

    [DllImport("vJoyInterface.dll", CallingConvention = CallingConvention.Cdecl)]
    static extern void RelinquishVJD(uint rID);

    [DllImport("vJoyInterface.dll", CallingConvention = CallingConvention.Cdecl)]
    static extern int GetVJDStatus(uint rID);

    [DllImport("vJoyInterface.dll", CallingConvention = CallingConvention.Cdecl)]
    static extern bool SetAxis(int Value, uint rID, uint Axis);

    [DllImport("vJoyInterface.dll", CallingConvention = CallingConvention.Cdecl)]
    static extern bool SetBtn(bool Value, uint rID, byte nBtn);

    [DllImport("vJoyInterface.dll", CallingConvention = CallingConvention.Cdecl)]
    static extern bool SetContPov(uint Value, uint rID, byte nPov);

    static int MapAxis(short val, bool invert)
    {
        int v = val;
        if (invert) v = (v == -32768) ? 32767 : -v;
        return (int)(1L + ((long)(v + 32768) * 32767L) / 65535L);
    }

    static int MapCombinedTriggers(byte lt, byte rt)
    {
        int z = 16384 + ((lt - rt) * 16384) / 255;
        if (z < 1) z = 1;
        if (z > 32768) z = 32768;
        return z;
    }

    static uint MapPov(ushort buttons)
    {
        int dpad = buttons & 0x0F;
        switch (dpad)
        {
            case 0x01: return 0;
            case 0x09: return 4500;
            case 0x08: return 9000;
            case 0x0A: return 13500;
            case 0x02: return 18000;
            case 0x06: return 22500;
            case 0x04: return 27000;
            case 0x05: return 31500;
            default:   return 0xFFFFFFFF;
        }
    }

    static void Main()
    {
        if (!vJoyEnabled())
        {
            Console.WriteLine("Error: vJoy driver is not enabled.");
            return;
        }

        AcquireVJD(VJD_ID);
        ResetVJD(VJD_ID);

        UdpClient udp = new UdpClient(PORT);
        IPEndPoint ep = new IPEndPoint(IPAddress.Any, 0);
        bool connected = false;

        Console.WriteLine("XboxReceiver listening on UDP port " + PORT + ". Waiting for transceiver...");

        try
        {
            while (true)
            {
                byte[] data = udp.Receive(ref ep);
                if (data.Length < 12) continue;

                if (!connected)
                {
                    Console.WriteLine("Transceiver connected from " + ep.Address);
                    connected = true;
                }

                int status = GetVJDStatus(VJD_ID);
                if (status == 1) AcquireVJD(VJD_ID);

                ushort btns = BitConverter.ToUInt16(data, 0);
                byte lt = data[2];
                byte rt = data[3];
                short lx = BitConverter.ToInt16(data, 4);
                short ly = BitConverter.ToInt16(data, 6);
                short rx = BitConverter.ToInt16(data, 8);
                short ry = BitConverter.ToInt16(data, 10);

                SetAxis(MapAxis(lx, false),          VJD_ID, 0x30); // X
                SetAxis(MapAxis(ly, true),           VJD_ID, 0x31); // Y
                SetAxis(MapCombinedTriggers(lt, rt), VJD_ID, 0x32); // Z (LT/RT)
                SetAxis(MapAxis(rx, false),          VJD_ID, 0x33); // Rx
                SetAxis(MapAxis(ry, true),           VJD_ID, 0x34); // Ry

                SetContPov(MapPov(btns), VJD_ID, 1);

                SetBtn((btns & 0x1000) != 0, VJD_ID, 1);
                SetBtn((btns & 0x2000) != 0, VJD_ID, 2);
                SetBtn((btns & 0x4000) != 0, VJD_ID, 3);
                SetBtn((btns & 0x8000) != 0, VJD_ID, 4);
                SetBtn((btns & 0x0100) != 0, VJD_ID, 5);
                SetBtn((btns & 0x0200) != 0, VJD_ID, 6);
                SetBtn((btns & 0x0020) != 0, VJD_ID, 7);
                SetBtn((btns & 0x0010) != 0, VJD_ID, 8);
                SetBtn((btns & 0x0040) != 0, VJD_ID, 9);
                SetBtn((btns & 0x0080) != 0, VJD_ID, 10);
            }
        }
        finally
        {
            RelinquishVJD(VJD_ID);
            udp.Close();
        }
    }
}