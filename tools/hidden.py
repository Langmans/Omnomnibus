"""Runs a program on a desktop of its own that nobody sees, so that its window never takes the keyboard from who is at work:
py tools/hidden.py <program> [arguments]

How: https://learn.microsoft.com/windows/win32/winstation/desktops"""

import ctypes
import subprocess
import sys
from ctypes import wintypes

GENERIC_ALL, BELOW_NORMAL, NO_CONSOLE, USE_HANDLES = 0x10000000, 0x4000, 0x08000000, 0x100
STILL_BUSY, FOREVER, INHERIT = 0x102, 0xFFFFFFFF, 1


class Startup(ctypes.Structure):
    _fields_ = [("size", wintypes.DWORD), ("reserved", wintypes.LPWSTR), ("desktop", wintypes.LPWSTR),
                ("title", wintypes.LPWSTR), ("place", wintypes.DWORD * 7), ("flags", wintypes.DWORD),
                ("show", wintypes.WORD), ("more", wintypes.WORD), ("reserved2", ctypes.c_void_p),
                ("input", wintypes.HANDLE), ("output", wintypes.HANDLE), ("error", wintypes.HANDLE)]


class Process(ctypes.Structure):
    _fields_ = [("process", wintypes.HANDLE), ("thread", wintypes.HANDLE), ("id", wintypes.DWORD),
                ("threadId", wintypes.DWORD)]


class Hidden:
    """As subprocess.Popen, as far as it is needed here."""

    def __init__(self, words, cwd=None):
        self.windows, user = ctypes.WinDLL("kernel32", use_last_error=True), ctypes.WinDLL("user32", use_last_error=True)
        user.CreateDesktopW.restype = self.windows.GetStdHandle.restype = wintypes.HANDLE
        self.windows.GetStdHandle.argtypes = [wintypes.DWORD]
        self.windows.WaitForSingleObject.argtypes = [wintypes.HANDLE, wintypes.DWORD]
        self.windows.TerminateProcess.argtypes = [wintypes.HANDLE, wintypes.UINT]
        self.windows.GetExitCodeProcess.argtypes = [wintypes.HANDLE, ctypes.POINTER(wintypes.DWORD)]
        self.windows.SetHandleInformation.argtypes = [wintypes.HANDLE, wintypes.DWORD, wintypes.DWORD]
        # It is there for as long as somebody holds on to it.
        self.desktop = user.CreateDesktopW("OmnomnibusHidden", None, None, 0, GENERIC_ALL, None)
        if not self.desktop:
            raise ctypes.WinError(ctypes.get_last_error())
        start, self.made = Startup(), Process()
        start.size, start.desktop, start.flags = ctypes.sizeof(start), "OmnomnibusHidden", USE_HANDLES
        start.input, start.output, start.error = (self.windows.GetStdHandle(-n & FOREVER) for n in (10, 11, 12))
        for handle in (start.input, start.output, start.error):
            self.windows.SetHandleInformation(handle, INHERIT, INHERIT)
        if not self.windows.CreateProcessW(None, ctypes.create_unicode_buffer(subprocess.list2cmdline(words)), None, None,
                                           True, BELOW_NORMAL | NO_CONSOLE, None, cwd and str(cwd), ctypes.byref(start),
                                           ctypes.byref(self.made)):
            raise ctypes.WinError(ctypes.get_last_error())

    def wait(self, seconds=None):
        left = FOREVER if seconds is None else int(seconds * 1000)
        if self.windows.WaitForSingleObject(self.made.process, left) == STILL_BUSY:
            raise subprocess.TimeoutExpired("the program", seconds)
        return self.poll()

    def poll(self):
        if self.windows.WaitForSingleObject(self.made.process, 0) == STILL_BUSY:
            return None
        code = wintypes.DWORD()
        self.windows.GetExitCodeProcess(self.made.process, ctypes.byref(code))
        return code.value

    def kill(self):
        self.windows.TerminateProcess(self.made.process, 1)


if __name__ == "__main__":
    if len(sys.argv) < 2:
        raise SystemExit(__doc__)
    program = Hidden(sys.argv[1:])
    try:
        sys.exit(program.wait(600))
    finally:
        program.kill()
