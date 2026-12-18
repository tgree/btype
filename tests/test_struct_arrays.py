import unittest

import btype


class Point(btype.Struct):
    x = btype.uint32_t(0xFFFFFFFF)
    y = btype.uint32_t(0xFFFFFFFF)


class Shape(btype.Struct):
    count  = btype.uint32_t()
    points = btype.Array(Point(), 2)


class Drawing(btype.Struct):
    shape = Shape()


class TestStructArrays(unittest.TestCase):
    '''
    Each struct must own the structs in its arrays: changing one must
    never change another struct or the defaults of later ones.
    '''
    @unittest.expectedFailure
    def test_defaults_not_shared(self):
        a = Drawing()
        b = Drawing()
        self.assertIsNot(a.shape.points[0], b.shape.points[0])

        a.shape.points[0].x = 1
        self.assertEqual(b.shape.points[0].x, 0xFFFFFFFF)
        self.assertEqual(Drawing().shape.points[0].x, 0xFFFFFFFF)

    @unittest.expectedFailure
    def test_assign_list_copies(self):
        p = Point(x=1, y=2)
        s = Shape()
        s.points = [p, Point()]
        p.x = 3
        self.assertEqual(s.points[0].x, 1)

    @unittest.expectedFailure
    def test_assign_elem_copies(self):
        p = Point(x=1, y=2)
        s = Shape()
        s.points[0] = p
        p.x = 3
        self.assertEqual(s.points[0].x, 1)

    @unittest.expectedFailure
    def test_assign_slice_copies(self):
        p = Point(x=1, y=2)
        s = Shape()
        s.points[0:1] = [p]
        p.x = 3
        self.assertEqual(s.points[0].x, 1)

    @unittest.expectedFailure
    def test_assign_struct_copies(self):
        s = Shape()
        s.points[0].x = 1
        d = Drawing()
        d.shape = s
        s.points[0].x = 3
        self.assertEqual(d.shape.points[0].x, 1)


if __name__ == '__main__':
    unittest.main()
