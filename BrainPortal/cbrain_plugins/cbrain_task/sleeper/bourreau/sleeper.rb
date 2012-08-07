
#
# CBRAIN Project
#
# Copyright (C) 2008-2012
# The Royal Institution for the Advancement of Learning
# McGill University
#
# This program is free software: you can redistribute it and/or modify
# it under the terms of the GNU General Public License as published by
# the Free Software Foundation, either version 3 of the License, or
# (at your option) any later version.
#
# This program is distributed in the hope that it will be useful,
# but WITHOUT ANY WARRANTY; without even the implied warranty of
# MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
# GNU General Public License for more details.
#
# You should have received a copy of the GNU General Public License
# along with this program.  If not, see <http://www.gnu.org/licenses/>.  
#

# A dummy task (subclass of ClusterTask) that simply sleeps for a few seconds.
class CbrainTask::Sleeper < ClusterTask

  Revision_info=CbrainFileRevision[__FILE__] #:nodoc:

  def setup #:nodoc:
    io = File.new("testsetup.txt","w")
    io.puts "Hello #{self.bname_tid}\n"
    io.close
    true
  end

  def cluster_commands #:nodoc:
    params  = self.params
    howlong = params[:howlong]
    howlong = 2000 if howlong.blank? || howlong.to_i <= 0 || howlong.to_i > 2000
    [
      "pwd",
      "env",
      "cat testsetup.txt",
      "ls /does/not/exist",
      "sleep #{howlong.to_i}"
    ]
  end

  def save_results #:nodoc:
    self.addlog("There are no results to save in this dummy task.")
    true
  end

end

