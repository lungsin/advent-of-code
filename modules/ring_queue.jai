// Inspired by: https://www.snellman.net/blog/archive/2016-12-13-ring-buffers/

RingQueue :: struct($type: Type, $capacity: u64) {
    items: [capacity]type = ---;
    read: u64;
    write: u64;
}

queue_is_empty :: (using queue: *RingQueue) -> bool {
    return read == write;
}

queue_is_full :: (using queue: *RingQueue) -> bool {
    return write - read == capacity;
}

queue_size :: (using queue: *RingQueue) -> s64 {
    return xx (write - read);
}

queue_reset :: (using queue: *RingQueue) {
    read = 0;
    write = 0;
}

queue_tidy :: (using queue: *RingQueue) {
    if queue_is_empty(queue) {
        queue_reset(queue);
    }
}

queue_push :: (using queue: *RingQueue, item: queue.type) {
    assert(!queue_is_full(queue));
    index := wrapped_index(queue, write);
    items[index] = item;
    write += 1;
}

queue_pop :: (using queue: *RingQueue) {
    assert(!queue_is_empty(queue));
    read += 1;
}

queue_peek :: (using queue: *RingQueue) -> *queue.type {
    if queue_is_empty(queue) {
        return null;
    }

    index := wrapped_index(queue, read);
    return *items[index];
}

queue_pop_value :: (using queue: *RingQueue) -> queue.type {
    assert(!queue_is_empty(queue));
    index := wrapped_index(queue, read);
    read += 1;
    return items[index];
}

queue_pop_ptr :: (using queue: *RingQueue) -> *queue.type {
    assert(!queue_is_empty(queue));
    index := wrapped_index(queue, read);
    read += 1;
    return *items[index];
}

#scope_file

wrapped_index :: (using queue: *RingQueue, index: u64) -> u64 {
    return index & (capacity - 1);
}

// UNIT TESTS

DO_UNIT_TEST :: false;
#if DO_UNIT_TEST {
    test_queue :: () {
        q: RingQueue(u32, 4);

        assert_true(queue_is_empty(*q));
        assert_false(queue_is_full(*q));
        assert_equal(queue_size(*q), 0);

        queue_push(*q, 5);
        assert_false(queue_is_empty(*q));
        assert_false(queue_is_full(*q));
        assert_equal(queue_size(*q), 1);

        queue_push(*q, 50);
        queue_push(*q, 500);
        queue_push(*q, 5000);
        assert_true(queue_is_full(*q));
        assert_equal(queue_size(*q), 4);

        // Asserts:
        // i_assert := queue_push(*q, 10000);

        i := queue_pop_value(*q);
        assert_false(queue_is_empty(*q));
        assert_false(queue_is_full(*q));
        assert_equal(queue_size(*q), 3);
        assert_equal(i, 5);

        i = queue_pop_value(*q);
        i = queue_pop_value(*q);
        i = queue_pop_value(*q);
        assert_true(queue_is_empty(*q));
        assert_false(queue_is_full(*q));
        assert_equal(queue_size(*q), 0);
        assert_equal(i, 5000);

        // Asserts:
        // i = queue_pop_value(*q);

        queue_tidy(*q);
        assert_equal(q.read, 0);
        assert_equal(q.write, 0);
        queue_push(*q, 6);
        assert_equal(q.write, 1);
        ip := queue_pop_ptr(*q);
        assert_equal(q.read, 1);
        assert_equal(ip.*, 6);
        queue_push(*q, 60);
        queue_push(*q, 600);
        queue_push(*q, 6000);
        assert_equal(ip.*, 6);

        // Warning!
        queue_push(*q, 6000);
        assert_equal(ip.*, 6000);
    }

    #run test_queue();
}
#import "Basic";
