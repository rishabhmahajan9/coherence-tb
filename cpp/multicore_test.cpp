
#include <iostream>
#include <queue>
#include <vector>
#include <cstdint>
#include <map>
#include "svdpi.h"

struct request_t {
  uint16_t addr;
  uint8_t  data;
  uint8_t  wr_en;
  int      core_id;
};

std::queue<request_t> request_queues[4];
std::map<uint16_t, uint8_t> reference_memory;

extern "C" void cpp_gen_request(int core_id, uint16_t addr, uint8_t data, uint8_t wr_en) {
  request_t req;
  req.addr    = addr;
  req.data    = data;
  req.wr_en   = wr_en;
  req.core_id = core_id;
  
  request_queues[core_id].push(req);
  
  if (wr_en) {
    reference_memory[addr] = data;
    std::cout << "[C++] Core " << core_id << " WR addr=0x" << std::hex << addr << " data=0x" << (int)data << std::dec << std::endl;
  } else {
    std::cout << "[C++] Core " << core_id << " RD addr=0x" << std::hex << addr << std::dec << std::endl;
  }
}

extern "C" int cpp_has_request(int core_id) {
  return !request_queues[core_id].empty();
}

extern "C" void cpp_get_request(int core_id, uint16_t* addr, uint8_t* data, uint8_t* wr_en) {
  if (!request_queues[core_id].empty()) {
    request_t req = request_queues[core_id].front();
    request_queues[core_id].pop();
    *addr  = req.addr;
    *data  = req.data;
    *wr_en = req.wr_en;
  }
}

extern "C" void cpp_check_coherence(int core_id, uint16_t addr, uint8_t data) {
  if (reference_memory.count(addr)) {
    if (reference_memory[addr] != data) {
      std::cerr << "[C++] ERROR: Coherence mismatch for Core " << core_id 
                << " addr=0x" << std::hex << addr 
                << " expected=0x" << (int)reference_memory[addr] 
                << " got=0x" << (int)data << std::dec << std::endl;
    } else {
      std::cout << "[C++] SUCCESS: Coherence check passed for Core " << core_id 
                << " addr=0x" << std::hex << addr 
                << " data=0x" << (int)data << std::dec << std::endl;
    }
  } else {
      std::cout << "[C++] INFO: Read from uninitialized address 0x" << std::hex << addr << std::dec << std::endl;
  }
}
